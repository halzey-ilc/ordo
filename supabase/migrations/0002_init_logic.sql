-- 0002_init_logic: функции и триггеры, которые держат инварианты ТЗ.
--
-- Инварианты:
--   1. IMEI уникален в организации среди единиц, которые у магазина.
--   2. Продажа серийного товара всегда ссылается на serial_unit_id.
--   3. Остаток меняется только через stock_movements; движения неизменяемы.
--   4. Чеки, оплаты, долги не удаляются: отмена = статус + обратные движения.
--   5. Себестоимость фиксируется в строке чека в момент продажи (сервером).
--   6. Журнал действий только дополняется.
--   7. Офлайн-конфликт «один IMEI продан дважды» не отбрасывается, а
--      сохраняется с тревогой владельцу.
--
-- Все функции с security definer живут в схеме private, которую PostgREST
-- не публикует, и фиксируют search_path, чтобы их нельзя было подменить.

-- -------------------------------------------------------------------------
-- updated_at и created_by
-- -------------------------------------------------------------------------

create function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

-- created_by берётся из токена, а не из данных клиента: подделать автора
-- операции нельзя. Без токена (сид, сервисные задачи) остаётся как передано.
create function private.set_created_by()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  else
    new.created_by := old.created_by;
  end if;
  return new;
end;
$$;

do $$
declare
  t record;
begin
  for t in
    select table_name from information_schema.columns
    where table_schema = 'public' and column_name = 'updated_at'
  loop
    execute format(
      'create trigger set_updated_at before update on public.%I
         for each row execute function private.set_updated_at()',
      t.table_name
    );
  end loop;

  for t in
    select table_name from information_schema.columns
    where table_schema = 'public' and column_name = 'created_by'
  loop
    execute format(
      'create trigger set_created_by before insert or update on public.%I
         for each row execute function private.set_created_by()',
      t.table_name
    );
  end loop;
end;
$$;

-- -------------------------------------------------------------------------
-- Профиль при регистрации
-- -------------------------------------------------------------------------

create function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, phone, full_name)
  values (new.id, new.phone, new.raw_user_meta_data ->> 'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- -------------------------------------------------------------------------
-- 1. IMEI: пересечение imei1 одной единицы с imei2 другой
-- -------------------------------------------------------------------------

-- Совпадения в одной колонке ловят частичные уникальные индексы из 0001.
-- Здесь — перекрёстный случай: у двухсимочного телефона два IMEI, и каждый
-- не должен совпадать ни с одним IMEI другой единицы на складе.
create function private.check_serial_unit_imei()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  conflict_id uuid;
begin
  if new.status not in ('in_stock', 'reserved', 'in_transfer') then
    return new;
  end if;
  select id into conflict_id
  from public.serial_units su
  where su.org_id = new.org_id
    and su.id <> new.id
    and su.status in ('in_stock', 'reserved', 'in_transfer')
    and (
      su.imei1 in (new.imei1, new.imei2)
      or su.imei2 in (new.imei1, new.imei2)
    )
  limit 1;
  if conflict_id is not null then
    raise exception 'IMEI already in stock (unit %)', conflict_id
      using errcode = 'unique_violation';
  end if;
  return new;
end;
$$;

create trigger check_imei
  before insert or update of imei1, imei2, status on public.serial_units
  for each row execute function private.check_serial_unit_imei();

-- -------------------------------------------------------------------------
-- 2. Серийный товар: ссылка на единицу обязательна и согласована
-- -------------------------------------------------------------------------

create function private.check_serial_reference()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  product_tracking text;
  unit_variant uuid;
begin
  select p.tracking into product_tracking
  from public.product_variants v
  join public.products p on p.org_id = v.org_id and p.id = v.product_id
  where v.org_id = new.org_id and v.id = new.variant_id;

  if product_tracking = 'serial' and new.serial_unit_id is null then
    raise exception 'serial product requires serial_unit_id (% %)',
      tg_table_name, new.id
      using errcode = 'check_violation';
  end if;
  if product_tracking = 'quantity' and new.serial_unit_id is not null then
    raise exception 'quantity product cannot reference serial unit (% %)',
      tg_table_name, new.id
      using errcode = 'check_violation';
  end if;
  if new.serial_unit_id is not null then
    select variant_id into unit_variant
    from public.serial_units
    where org_id = new.org_id and id = new.serial_unit_id;
    if unit_variant is distinct from new.variant_id then
      raise exception 'serial unit % belongs to another variant',
        new.serial_unit_id
        using errcode = 'check_violation';
    end if;
  end if;
  return new;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'sale_lines', 'stock_movements', 'receipt_lines',
    'transfer_lines', 'write_off_lines', 'inventory_lines'
  ]
  loop
    execute format(
      'create trigger check_serial_reference
         before insert or update of variant_id, serial_unit_id on public.%I
         for each row execute function private.check_serial_reference()',
      t
    );
  end loop;
end;
$$;

-- -------------------------------------------------------------------------
-- 3. Остатки: движения неизменяемы, кэш считается из движений
-- -------------------------------------------------------------------------

create function private.forbid_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception '% is append-only: % is not allowed', tg_table_name, tg_op
    using errcode = 'insufficient_privilege';
end;
$$;

create trigger stock_movements_append_only
  before update or delete on public.stock_movements
  for each row execute function private.forbid_change();

create trigger stock_movement_costs_append_only
  before update or delete on public.stock_movement_costs
  for each row execute function private.forbid_change();

create function private.apply_stock_movement()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.stock_balances (org_id, location_id, variant_id, qty)
  values (new.org_id, new.location_id, new.variant_id, new.qty)
  on conflict (location_id, variant_id)
  do update set qty = public.stock_balances.qty + excluded.qty,
                updated_at = now();
  return new;
end;
$$;

create trigger apply_stock_movement
  after insert on public.stock_movements
  for each row execute function private.apply_stock_movement();

-- Полный пересчёт кэша из движений: для проверки и восстановления.
create function private.rebuild_stock_balances(target_org uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  delete from public.stock_balances where org_id = target_org;
  insert into public.stock_balances (org_id, location_id, variant_id, qty)
  select org_id, location_id, variant_id, sum(qty)
  from public.stock_movements
  where org_id = target_org
  group by org_id, location_id, variant_id;
end;
$$;

-- -------------------------------------------------------------------------
-- 4. Документы не удаляются
-- -------------------------------------------------------------------------

-- Окончательное удаление — только владельцем через отдельную функцию,
-- которая включает ordo.allow_hard_delete на время транзакции (Фаза 1).
create function private.forbid_delete()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if coalesce(current_setting('ordo.allow_hard_delete', true), '') = 'on' then
    return old;
  end if;
  raise exception '% rows are never deleted: change status instead',
    tg_table_name
    using errcode = 'insufficient_privilege';
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'sales', 'sale_lines', 'payments', 'refunds', 'refund_lines',
    'trade_ins', 'debts', 'debt_payments', 'installment_schedule',
    'receipts', 'receipt_lines', 'transfers', 'transfer_lines',
    'write_offs', 'write_off_lines', 'inventories', 'inventory_lines',
    'shifts', 'serial_units', 'sale_line_costs', 'serial_unit_costs',
    'receipt_line_costs', 'expenses'
  ]
  loop
    execute format(
      'create trigger forbid_delete before delete on public.%I
         for each row execute function private.forbid_delete()',
      t
    );
  end loop;
end;
$$;

-- -------------------------------------------------------------------------
-- 5 и 7. Строка чека: себестоимость, двойная продажа, цена ниже минимума
-- -------------------------------------------------------------------------

create function private.on_sale_line_inserted()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  cost bigint;
  cost_currency text;
  cost_source text := 'unknown';
  min_price bigint;
  other_sale uuid;
begin
  -- Себестоимость: у серийного товара — своей единицы, у штучного — средняя.
  if new.serial_unit_id is not null then
    select cost_minor, currency into cost, cost_currency
    from public.serial_unit_costs
    where org_id = new.org_id and id = new.serial_unit_id;
    if found then cost_source := 'serial'; end if;
  else
    select avg_cost_minor, currency into cost, cost_currency
    from public.variant_costs
    where org_id = new.org_id and id = new.variant_id;
    if found then cost_source := 'average'; end if;
  end if;

  insert into public.sale_line_costs (id, org_id, unit_cost_minor, currency, source)
  values (new.id, new.org_id, cost, cost_currency, cost_source)
  on conflict (id) do nothing;

  -- Один IMEI продан дважды (два устройства офлайн). Вторую продажу не
  -- отбрасываем: деньги уже взяты. Сохраняем и поднимаем тревогу владельцу.
  if new.serial_unit_id is not null then
    select sl.sale_id into other_sale
    from public.sale_lines sl
    join public.sales s on s.org_id = sl.org_id and s.id = sl.sale_id
    where sl.org_id = new.org_id
      and sl.serial_unit_id = new.serial_unit_id
      and sl.id <> new.id
      and sl.sale_id <> new.sale_id
      and s.status in ('held', 'completed')
    limit 1;
    if other_sale is not null then
      insert into public.alerts (org_id, kind, severity, entity, entity_id, payload)
      values (
        new.org_id, 'serial_sold_twice', 'critical', 'serial_units',
        new.serial_unit_id,
        jsonb_build_object(
          'sale_line_id', new.id, 'sale_id', new.sale_id,
          'other_sale_id', other_sale
        )
      );
    end if;
  end if;

  -- Цена за штуку после скидки ниже минимальной.
  select min_price_minor into min_price
  from public.product_variants
  where org_id = new.org_id and id = new.variant_id;
  if min_price is not null and new.total_minor < min_price * new.qty then
    insert into public.alerts (org_id, kind, severity, entity, entity_id, payload)
    values (
      new.org_id, 'price_below_min', 'warning', 'sale_lines', new.id,
      jsonb_build_object(
        'sale_id', new.sale_id, 'total_minor', new.total_minor,
        'min_total_minor', min_price * new.qty
      )
    );
  end if;
  return new;
end;
$$;

create trigger on_sale_line_inserted
  after insert on public.sale_lines
  for each row execute function private.on_sale_line_inserted();

-- Отмена чека, по которому уже прошла оплата.
create function private.on_sale_status_changed()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.status = 'cancelled' and old.status in ('completed', 'held')
     and exists (
       select 1 from public.payments
       where org_id = new.org_id and sale_id = new.id
     ) then
    insert into public.alerts (org_id, kind, severity, entity, entity_id, payload)
    values (
      new.org_id, 'sale_cancelled_after_payment', 'critical', 'sales', new.id,
      jsonb_build_object(
        'total_minor', new.total_minor, 'currency', new.currency,
        'cancelled_by', auth.uid(), 'reason', new.cancel_reason
      )
    );
  end if;
  return new;
end;
$$;

create trigger on_sale_status_changed
  after update of status on public.sales
  for each row
  when (old.status is distinct from new.status)
  execute function private.on_sale_status_changed();

-- Trade-in: принятый телефон получает себестоимость, равную оценке.
create function private.on_trade_in_saved()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.serial_unit_id is not null then
    insert into public.serial_unit_costs (id, org_id, cost_minor, currency)
    values (new.serial_unit_id, new.org_id, new.valuation_minor, new.currency)
    on conflict (id) do nothing;
  end if;
  return new;
end;
$$;

create trigger on_trade_in_saved
  after insert or update of serial_unit_id on public.trade_ins
  for each row execute function private.on_trade_in_saved();

-- -------------------------------------------------------------------------
-- 6. Журнал действий
-- -------------------------------------------------------------------------

create trigger audit_log_append_only
  before update or delete on public.audit_log
  for each row execute function private.forbid_change();

-- Кто, когда, что, до и после. Пишется сервером на каждое изменение
-- ключевых таблиц, поэтому обойти его с устройства нельзя.
create function private.audit_row()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  row_org uuid;
  row_id uuid;
begin
  if tg_op = 'DELETE' then
    row_org := old.org_id;
    row_id := old.id;
  else
    row_org := new.org_id;
    row_id := new.id;
  end if;
  insert into public.audit_log (org_id, actor_id, action, entity, entity_id, before, after)
  values (
    row_org,
    auth.uid(),
    lower(tg_op),
    tg_table_name,
    row_id,
    case when tg_op in ('UPDATE', 'DELETE') then to_jsonb(old) end,
    case when tg_op in ('INSERT', 'UPDATE') then to_jsonb(new) end
  );
  return null;
end;
$$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'sales', 'sale_lines', 'payments', 'refunds', 'trade_ins',
    'serial_units', 'serial_unit_costs', 'variant_costs', 'product_variants',
    'memberships', 'membership_locations', 'shifts', 'debts', 'debt_payments',
    'expenses', 'receipts', 'transfers', 'write_offs', 'inventories', 'fx_rates'
  ]
  loop
    execute format(
      'create trigger audit_row after insert or update or delete on public.%I
         for each row execute function private.audit_row()',
      t
    );
  end loop;
end;
$$;
