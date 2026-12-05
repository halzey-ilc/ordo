-- Перемещение между точками, списание и ревизия: документы одним вызовом,
-- как приход и продажа в 0008. Повтор того же документа ничего не меняет.
--
-- Списание и корректировка ревизии меняют остаток вручную, поэтому их
-- проводят только владелец и администратор (как в политике stock_movements).

alter table public.alerts drop constraint alerts_kind_check;
alter table public.alerts add constraint alerts_kind_check check (kind in (
  'serial_sold_twice', 'sale_cancelled_after_payment', 'discount_over_limit',
  'price_below_min', 'cash_mismatch', 'inventory_shortage', 'other'
));

-- Точка доступна и пользователь — владелец или администратор организации.
create function private.require_manager_location(p_location uuid)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  org uuid;
begin
  org := private.require_location(p_location);
  if org not in (select private.manager_org_ids()) then
    raise exception 'Только владелец или администратор'
      using errcode = '42501';
  end if;
  return org;
end;
$$;

revoke execute on function private.require_manager_location(uuid) from public;

-- Телефон должен лежать в этой точке на складе.
create function private.take_unit(
  p_unit uuid, p_location uuid, p_status text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.serial_units
  set status = p_status
  where id = p_unit and location_id = p_location and status = 'in_stock';
  if not found then
    raise exception 'unit_not_available' using errcode = 'P0001';
  end if;
end;
$$;

revoke execute on function private.take_unit(uuid, uuid, text) from public;

-- -------------------------------------------------------------------------
-- Перемещение
-- -------------------------------------------------------------------------

-- p: {id, from_location_id, to_location_id, note?,
--     lines: [{id, variant_id, serial_unit_id?, qty}]}
-- Отправка: товар уходит из точки сразу, телефоны — «в пути».
create function public.post_transfer(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  doc uuid := (p ->> 'id')::uuid;
  src uuid := (p ->> 'from_location_id')::uuid;
  dst uuid := (p ->> 'to_location_id')::uuid;
  org uuid;
  line jsonb;
  unit uuid;
  n integer;
begin
  org := private.require_location(src);
  if exists (select 1 from public.transfers where id = doc) then
    return doc;
  end if;
  if not exists (
    select 1 from public.locations where id = dst and org_id = org
  ) or dst = src then
    raise exception 'bad_destination' using errcode = 'P0001';
  end if;
  if jsonb_array_length(coalesce(p -> 'lines', '[]')) = 0 then
    raise exception 'empty_transfer' using errcode = 'P0001';
  end if;

  insert into public.transfers
    (id, org_id, from_location_id, to_location_id, status, note, sent_at,
     created_by)
  values
    (doc, org, src, dst, 'in_transit', nullif(btrim(p ->> 'note'), ''),
     now(), uid);

  for line in select * from jsonb_array_elements(p -> 'lines') loop
    unit := (line ->> 'serial_unit_id')::uuid;
    n := case when unit is null then (line ->> 'qty')::integer else 1 end;
    if n is null or n < 1 then
      raise exception 'bad_qty' using errcode = 'P0001';
    end if;
    if unit is not null then
      perform private.take_unit(unit, src, 'in_transfer');
    end if;
    insert into public.transfer_lines
      (id, org_id, transfer_id, variant_id, serial_unit_id, qty)
    values
      ((line ->> 'id')::uuid, org, doc, (line ->> 'variant_id')::uuid, unit, n);
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (org, src, (line ->> 'variant_id')::uuid, unit, -n, 'transfer_out',
       'transfer', doc, uid);
  end loop;
  return doc;
end;
$$;

-- p: {id}
-- Приёмка в точке назначения: товар появляется там, телефоны — на складе.
create function public.post_transfer_receive(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  t public.transfers;
  tl public.transfer_lines;
begin
  select * into t from public.transfers
  where id = (p ->> 'id')::uuid for update;
  if t.id is null then
    raise exception 'transfer_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(t.to_location_id);
  if t.status = 'received' then
    return t.id;
  end if;
  if t.status <> 'in_transit' then
    raise exception 'transfer_not_in_transit' using errcode = 'P0001';
  end if;

  for tl in select * from public.transfer_lines where transfer_id = t.id loop
    if tl.serial_unit_id is not null then
      update public.serial_units
      set status = 'in_stock', location_id = t.to_location_id
      where id = tl.serial_unit_id;
    end if;
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (t.org_id, t.to_location_id, tl.variant_id, tl.serial_unit_id, tl.qty,
       'transfer_in', 'transfer', t.id, uid);
  end loop;

  update public.transfers
  set status = 'received', received_at = now()
  where id = t.id;
  return t.id;
end;
$$;

-- -------------------------------------------------------------------------
-- Списание
-- -------------------------------------------------------------------------

-- p: {id, location_id, reason, note?,
--     lines: [{id, variant_id, serial_unit_id?, qty}]}
create function public.post_write_off(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  doc uuid := (p ->> 'id')::uuid;
  loc uuid := (p ->> 'location_id')::uuid;
  org uuid;
  line jsonb;
  unit uuid;
  n integer;
begin
  org := private.require_manager_location(loc);
  if exists (select 1 from public.write_offs where id = doc) then
    return doc;
  end if;
  if jsonb_array_length(coalesce(p -> 'lines', '[]')) = 0 then
    raise exception 'empty_write_off' using errcode = 'P0001';
  end if;

  insert into public.write_offs
    (id, org_id, location_id, reason, status, note, posted_at, created_by)
  values
    (doc, org, loc, coalesce(p ->> 'reason', 'other'), 'posted',
     nullif(btrim(p ->> 'note'), ''), now(), uid);

  for line in select * from jsonb_array_elements(p -> 'lines') loop
    unit := (line ->> 'serial_unit_id')::uuid;
    n := case when unit is null then (line ->> 'qty')::integer else 1 end;
    if n is null or n < 1 then
      raise exception 'bad_qty' using errcode = 'P0001';
    end if;
    if unit is not null then
      perform private.take_unit(unit, loc, 'written_off');
    end if;
    insert into public.write_off_lines
      (id, org_id, write_off_id, variant_id, serial_unit_id, qty)
    values
      ((line ->> 'id')::uuid, org, doc, (line ->> 'variant_id')::uuid, unit, n);
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (org, loc, (line ->> 'variant_id')::uuid, unit, -n, 'write_off',
       'write_off', doc, uid);
  end loop;
  return doc;
end;
$$;

-- -------------------------------------------------------------------------
-- Ревизия
-- -------------------------------------------------------------------------

-- p: {id, location_id, note?, lines: [
--   {id, variant_id, serial_unit_id?, expected_qty, counted_qty}]}
-- Корректировка = посчитано − ожидалось на устройстве в момент подсчёта.
-- Разница, а не абсолютный остаток: продажи, прошедшие офлайн во время
-- ревизии, не затираются. Ненайденный телефон списывается. Недостача —
-- тревога владельцу с суммой по цене продажи.
create function public.post_inventory(p jsonb)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  doc uuid := (p ->> 'id')::uuid;
  loc uuid := (p ->> 'location_id')::uuid;
  org uuid;
  line jsonb;
  unit uuid;
  variant uuid;
  delta integer;
  shortage bigint := 0;
  missing integer := 0;
begin
  org := private.require_manager_location(loc);
  if exists (select 1 from public.inventories where id = doc) then
    return 0;
  end if;

  insert into public.inventories
    (id, org_id, location_id, status, note, completed_at, created_by)
  values
    (doc, org, loc, 'completed', nullif(btrim(p ->> 'note'), ''), now(), uid);

  for line in select * from jsonb_array_elements(coalesce(p -> 'lines', '[]'))
  loop
    unit := (line ->> 'serial_unit_id')::uuid;
    variant := (line ->> 'variant_id')::uuid;
    delta := (line ->> 'counted_qty')::integer - (line ->> 'expected_qty')::integer;
    insert into public.inventory_lines
      (id, org_id, inventory_id, variant_id, serial_unit_id, expected_qty,
       counted_qty)
    values
      ((line ->> 'id')::uuid, org, doc, variant, unit,
       (line ->> 'expected_qty')::integer, (line ->> 'counted_qty')::integer);
    if delta = 0 then
      continue;
    end if;
    if unit is not null then
      if delta < 0 then
        update public.serial_units set status = 'written_off'
        where id = unit and location_id = loc and status = 'in_stock';
        if not found then
          continue;
        end if;
        delta := -1;
      else
        update public.serial_units set status = 'in_stock', location_id = loc
        where id = unit and status = 'written_off';
        if not found then
          continue;
        end if;
        delta := 1;
      end if;
    end if;
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (org, loc, variant, unit, delta, 'inventory_adjust', 'inventory', doc,
       uid);
    if delta < 0 then
      missing := missing - delta;
      shortage := shortage - delta * coalesce(
        (select sale_price_minor from public.product_variants where id = variant),
        0);
    end if;
  end loop;

  if missing > 0 then
    insert into public.alerts (org_id, kind, severity, entity, entity_id, payload)
    values (
      org, 'inventory_shortage',
      case when shortage >= 1000000 then 'critical' else 'warning' end,
      'inventories', doc,
      jsonb_build_object('qty', missing, 'amount', shortage, 'by', uid)
    );
  end if;
  return shortage;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'post_transfer', 'post_transfer_receive', 'post_write_off',
    'post_inventory'
  ] loop
    execute format('revoke execute on function public.%I(jsonb) from public, anon', f);
    execute format('grant execute on function public.%I(jsonb) to authenticated', f);
  end loop;
end;
$$;
