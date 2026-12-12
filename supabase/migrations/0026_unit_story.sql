-- Карточка телефона: фото именно этого аппарата, поставщик и накладная в
-- приходе, история с людьми и бронью.

-- -------------------------------------------------------------------------
-- Фото конкретного телефона
-- -------------------------------------------------------------------------

create table public.unit_photos (
  -- id приходит с устройства: повтор отправки не создаёт дубль (ADR 0002).
  id uuid primary key,
  org_id uuid not null,
  serial_unit_id uuid not null,
  -- Путь в бакете unit-photos: <org_id>/<serial_unit_id>/<uuid>.jpg.
  path text not null,
  -- На фото коробка, и IMEI на ней совпал с IMEI телефона.
  is_box boolean not null default false,
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  foreign key (org_id, serial_unit_id)
    references public.serial_units (org_id, id),
  check (path like org_id::text || '/' || serial_unit_id::text || '/%.jpg')
);
create index unit_photos_unit_idx
  on public.unit_photos (serial_unit_id, created_at);

alter table public.unit_photos enable row level security;
create policy unit_photos_select on public.unit_photos for select
  to authenticated using (org_id in (select private.user_org_ids()));
create trigger forbid_delete before delete on public.unit_photos
  for each row execute function private.forbid_delete();
create trigger audit_row after insert or update or delete on public.unit_photos
  for each row execute function private.audit_row();
alter publication powersync add table public.unit_photos;

-- На коробке IMEI целиком, поэтому бакет закрытый: только своя организация.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('unit-photos', 'unit-photos', false, 5242880, array['image/jpeg'])
on conflict (id) do nothing;
create policy unit_photos_files_insert on storage.objects for insert
  to authenticated with check (
    bucket_id = 'unit-photos'
    and private.photo_org(name) in (select private.user_org_ids())
  );
create policy unit_photos_files_select on storage.objects for select
  to authenticated using (
    bucket_id = 'unit-photos'
    and private.photo_org(name) in (select private.user_org_ids())
  );

-- p: {id, serial_unit_id, path, is_box}
create function public.post_unit_photo(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  doc uuid := (p ->> 'id')::uuid;
  unit public.serial_units;
begin
  select * into unit from public.serial_units
  where id = (p ->> 'serial_unit_id')::uuid;
  if unit.id is null then
    raise exception 'unit_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(unit.location_id);
  insert into public.unit_photos
    (id, org_id, serial_unit_id, path, is_box, created_by)
  values
    (doc, unit.org_id, unit.id, p ->> 'path',
     coalesce((p ->> 'is_box')::boolean, false), auth.uid())
  on conflict (id) do nothing;
  return doc;
end;
$$;

-- -------------------------------------------------------------------------
-- Приход: от кого и по какой накладной
-- -------------------------------------------------------------------------

-- К полям 0008 добавлены supplier (имя: найдём или заведём контакт) и note.
create or replace function public.post_receipt(p jsonb)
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
  cur text := coalesce(p ->> 'currency', 'KGS');
  fx bigint := (p ->> 'fx_rate_micros')::bigint;
  can_cost boolean;
  supplier_name text := left(btrim(p ->> 'supplier'), 200);
  supplier uuid;
  line jsonb;
  unit uuid;
  variant uuid;
  n integer;
  cost bigint;
  movement uuid;
  old_avg bigint;
  old_qty integer;
begin
  org := private.require_location(loc);
  if exists (select 1 from public.receipts where id = doc) then
    return doc;
  end if;
  if jsonb_array_length(coalesce(p -> 'lines', '[]')) = 0 then
    raise exception 'empty_receipt' using errcode = 'P0001';
  end if;
  if supplier_name <> '' then
    select c.id into supplier from public.contacts c
    where c.org_id = org and c.kind = 'supplier' and c.archived_at is null
      and lower(c.name) = lower(supplier_name)
    order by c.created_at limit 1;
    if supplier is null then
      insert into public.contacts (org_id, kind, name, created_by)
      values (org, 'supplier', supplier_name, uid)
      returning id into supplier;
    end if;
  end if;
  can_cost := org in (select private.finance_org_ids());

  insert into public.receipts
    (id, org_id, location_id, supplier_id, status, currency, fx_rate_micros, note,
     posted_at, created_by)
  values
    (doc, org, loc, supplier, 'posted', cur, fx,
     nullif(left(btrim(p ->> 'note'), 200), ''), now(), uid);

  for line in select * from jsonb_array_elements(p -> 'lines') loop
    variant := (line ->> 'variant_id')::uuid;
    n := coalesce((line ->> 'qty')::integer, 1);
    unit := null;
    if line ? 'serial' then
      unit := (line -> 'serial' ->> 'id')::uuid;
      n := 1;
      insert into public.serial_units
        (id, org_id, variant_id, location_id, imei1, imei2, serial_number,
         condition, battery_pct, status, created_by)
      values
        (unit, org, variant, loc,
         nullif(line -> 'serial' ->> 'imei1', ''),
         nullif(line -> 'serial' ->> 'imei2', ''),
         nullif(line -> 'serial' ->> 'serial_number', ''),
         coalesce(line -> 'serial' ->> 'condition', 'new'),
         (line -> 'serial' ->> 'battery_pct')::smallint,
         'in_stock', uid);
    end if;

    insert into public.receipt_lines
      (id, org_id, receipt_id, variant_id, serial_unit_id, qty)
    values
      ((line ->> 'id')::uuid, org, doc, variant, unit, n);

    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (org, loc, variant, unit, n, 'receipt', 'receipt', doc, uid)
    returning id into movement;

    cost := (line ->> 'unit_cost_minor')::bigint;
    if can_cost and cost is not null then
      insert into public.receipt_line_costs (id, org_id, unit_cost_minor, currency)
      values ((line ->> 'id')::uuid, org, cost, cur);
      insert into public.stock_movement_costs (id, org_id, unit_cost_minor, currency)
      values (movement, org, cost, cur);
      if unit is not null then
        insert into public.serial_unit_costs
          (id, org_id, cost_minor, currency, fx_rate_micros)
        values (unit, org, cost, cur, fx);
      else
        -- Средняя себестоимость штучного товара по организации. Остаток до
        -- прихода = текущий минус только что принятое.
        select avg_cost_minor into old_avg
        from public.variant_costs
        where id = variant and currency = cur;
        select greatest(coalesce(sum(qty), 0) - n, 0) into old_qty
        from public.stock_balances
        where org_id = org and variant_id = variant;
        insert into public.variant_costs (id, org_id, avg_cost_minor, currency)
        values (
          variant, org,
          case when old_avg is null or old_qty = 0 then cost
               else round((old_avg * old_qty + cost * n)::numeric / (old_qty + n))
          end,
          cur
        )
        on conflict (id) do update
          set avg_cost_minor = excluded.avg_cost_minor,
              currency = excluded.currency,
              updated_at = now();
      end if;
    end if;
  end loop;
  return doc;
end;
$$;

-- -------------------------------------------------------------------------
-- История телефона с людьми
-- -------------------------------------------------------------------------

-- Чего нет на телефоне: проведённые приходы и перемещения на устройство не
-- синхронизируются, а брони Маркета живут только на сервере.
create function public.unit_story(p_unit uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  unit public.serial_units;
begin
  select * into unit from public.serial_units where id = p_unit;
  if unit.id is null then
    raise exception 'unit_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(unit.location_id);
  return jsonb_build_object(
    'received', (
      select jsonb_build_object(
        'supplier', c.name, 'person', pr.full_name, 'note', r.note)
      from public.receipt_lines rl
      join public.receipts r on r.id = rl.receipt_id
      left join public.contacts c on c.id = r.supplier_id
      left join public.profiles pr on pr.id = r.created_by
      where rl.serial_unit_id = unit.id and r.status = 'posted'
      order by r.created_at desc limit 1
    ),
    'transfers', coalesce((
      select jsonb_agg(pr.full_name order by t.sent_at)
      from public.transfer_lines tl
      join public.transfers t on t.id = tl.transfer_id
      left join public.profiles pr on pr.id = t.created_by
      where tl.serial_unit_id = unit.id and t.sent_at is not null
    ), '[]'::jsonb),
    -- exact: собрали именно этот телефон. Иначе ждут такую же модель.
    'booking', case when unit.status in ('in_stock', 'reserved') then (
      select jsonb_build_object(
        'code', o.code, 'at', o.created_at, 'buyer', pr.full_name,
        'exact', o.serial_unit_id is not null)
      from public.online_orders o
      left join public.profiles pr on pr.id = o.buyer_id
      where o.org_id = unit.org_id and o.status in ('new', 'ready')
        and (o.serial_unit_id = unit.id
             or (o.serial_unit_id is null and o.variant_id = unit.variant_id
                 and (o.location_id is null or o.location_id = unit.location_id)))
      order by (o.serial_unit_id is not null) desc, o.created_at limit 1
    ) end
  );
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array['post_unit_photo(jsonb)', 'unit_story(uuid)'] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;
