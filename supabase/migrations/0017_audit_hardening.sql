-- Итоги аудита.
--
-- 1. Деньги и остатки меняются только серверными функциями (post_sale,
--    post_refund, ...). Прямые INSERT/UPDATE через API позволяли продавцу
--    своим токеном поправить сумму оплаты, вписать возврат без документа
--    или сдвинуть остаток. Политики записи на этих таблицах убираем: RLS
--    без политики запрещает всё, а функции SECURITY DEFINER её обходят.
-- 2. Возврат товара, проданного в долг: сначала гасится долг, деньгами
--    выдаётся только то, что покупатель реально заплатил.
-- 3. Два возврата одной строки одновременно больше не проходят оба: чек
--    блокируется. Последний возврат строки забирает остаток от деления.
-- 4. Индексы под возвраты, закрытие смены и долги.

do $$
declare
  t text;
begin
  foreach t in array array[
    'sales', 'sale_lines', 'payments', 'refunds', 'refund_lines',
    'trade_ins', 'serial_units', 'serial_unit_costs', 'stock_movements',
    'stock_movement_costs', 'receipts', 'receipt_lines', 'receipt_line_costs',
    'shifts', 'debts', 'debt_payments', 'installment_schedule', 'reminders',
    'expenses', 'transfers', 'transfer_lines', 'write_offs',
    'write_off_lines', 'inventories', 'inventory_lines', 'variant_costs'
  ] loop
    execute format('drop policy if exists %1$s_insert on public.%1$I', t);
    execute format('drop policy if exists %1$s_update on public.%1$I', t);
    execute format(
      'revoke insert, update, delete, truncate on public.%I '
      'from anon, authenticated', t);
  end loop;
end;
$$;

-- Сколько возврат погасил долга по чеку. amount_minor остаётся суммой,
-- выданной покупателю: касса смены и зачёт обмена считаются как раньше.
alter table public.refunds
  add column debt_reduction_minor bigint not null default 0
    check (debt_reduction_minor >= 0);

-- Остаток долга чека: принцип минус оплаты минус погашенное возвратами.
create function private.debt_left(p_debt uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select d.principal_minor
    - coalesce((select sum(dp.amount_minor) from public.debt_payments dp
                where dp.debt_id = d.id), 0)
    - coalesce((select sum(r.debt_reduction_minor) from public.refunds r
                where r.sale_id = d.sale_id), 0)
  from public.debts d
  where d.id = p_debt
$$;

-- Гасит график рассрочки по порядку, как платёж.
create function private.apply_to_schedule(p_debt uuid, p_amount bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  left_to_apply bigint := p_amount;
  step record;
  part bigint;
begin
  for step in
    select id, amount_minor - paid_minor as rest
    from public.installment_schedule
    where debt_id = p_debt and paid_minor < amount_minor
    order by seq
  loop
    exit when left_to_apply <= 0;
    part := least(step.rest, left_to_apply);
    update public.installment_schedule
    set paid_minor = paid_minor + part
    where id = step.id;
    left_to_apply := left_to_apply - part;
  end loop;
end;
$$;

revoke all on function private.debt_left(uuid) from public, anon, authenticated;
revoke all on function private.apply_to_schedule(uuid, bigint)
  from public, anon, authenticated;

create or replace function public.post_refund(p jsonb)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  doc uuid := (p ->> 'id')::uuid;
  sa public.sales;
  sl public.sale_lines;
  d public.debts;
  line jsonb;
  n integer;
  already integer;
  already_amount bigint;
  part bigint;
  total bigint := 0;
  reduction bigint := 0;
  debt_rest bigint;
begin
  -- Блокировка чека: параллельный возврат той же строки ждёт и видит
  -- уже вернувшиеся штуки.
  select * into sa from public.sales
  where id = (p ->> 'sale_id')::uuid for update;
  if sa.id is null then
    raise exception 'sale_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(sa.location_id);
  if exists (select 1 from public.refunds where id = doc) then
    return (select amount_minor from public.refunds where id = doc);
  end if;
  if jsonb_array_length(coalesce(p -> 'lines', '[]')) = 0 then
    raise exception 'empty_refund' using errcode = 'P0001';
  end if;

  insert into public.refunds
    (id, org_id, sale_id, location_id, shift_id, kind, reason, method,
     amount_minor, currency, created_by)
  values
    (doc, sa.org_id, sa.id, sa.location_id, (p ->> 'shift_id')::uuid,
     coalesce(p ->> 'kind', 'refund'), nullif(btrim(p ->> 'reason'), ''),
     p ->> 'method', 0, sa.currency, uid);

  for line in select * from jsonb_array_elements(p -> 'lines') loop
    select * into sl from public.sale_lines
    where id = (line ->> 'sale_line_id')::uuid and sale_id = sa.id;
    if sl.id is null then
      raise exception 'line_not_found' using errcode = 'P0001';
    end if;
    n := (line ->> 'qty')::integer;
    select coalesce(sum(rl.qty), 0), coalesce(sum(rl.amount_minor), 0)
    into already, already_amount
    from public.refund_lines rl where rl.sale_line_id = sl.id;
    if n is null or n < 1 or already + n > sl.qty then
      raise exception 'refund_too_many' using errcode = 'P0001';
    end if;
    -- Последние штуки строки забирают остаток от деления: 3 возврата
    -- по одной из 100 сом за 3 штуки дают 33 + 33 + 34, а не 99.
    if already + n = sl.qty then
      part := sl.total_minor - already_amount;
    else
      part := sl.total_minor * n / sl.qty;
    end if;
    total := total + part;
    insert into public.refund_lines
      (id, org_id, refund_id, sale_line_id, qty, amount_minor)
    values
      ((line ->> 'id')::uuid, sa.org_id, doc, sl.id, n, part);
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (sa.org_id, sa.location_id, sl.variant_id, sl.serial_unit_id, n,
       'refund', 'refund', doc, uid);
    if sl.serial_unit_id is not null then
      update public.serial_units
      set status = 'in_stock', sold_at = null, location_id = sa.location_id
      where id = sl.serial_unit_id;
    end if;
  end loop;

  -- Чек в долг: возвращённый товар сначала гасит долг. Иначе покупатель
  -- получил бы деньги, которых не платил, и остался бы должен.
  select * into d from public.debts
  where sale_id = sa.id and status = 'open' for update;
  if d.id is not null then
    debt_rest := private.debt_left(d.id);
    reduction := greatest(least(total, debt_rest), 0);
    if reduction > 0 then
      perform private.apply_to_schedule(d.id, reduction);
      if debt_rest - reduction <= 0 then
        update public.debts
        set status = case
          when exists (select 1 from public.debt_payments
                       where debt_id = d.id) then 'paid'
          else 'cancelled' end
        where id = d.id;
      end if;
    end if;
  end if;

  update public.refunds
  set amount_minor = total - reduction, debt_reduction_minor = reduction
  where id = doc;
  return total - reduction;
end;
$$;

-- Оплата долга: погашенное возвратом тоже считается.
create or replace function public.pay_debt(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  doc uuid := (p ->> 'id')::uuid;
  d public.debts;
  amount bigint := (p ->> 'amount_minor')::bigint;
begin
  select * into d from public.debts where id = (p ->> 'debt_id')::uuid for update;
  if d.id is null then
    raise exception 'debt_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(d.location_id);
  if exists (select 1 from public.debt_payments where id = doc) then
    return doc;
  end if;

  insert into public.debt_payments
    (id, org_id, debt_id, shift_id, method, amount_minor, currency, paid_at,
     created_by)
  values
    (doc, d.org_id, d.id, (p ->> 'shift_id')::uuid, p ->> 'method', amount,
     d.currency, coalesce((p ->> 'paid_at')::timestamptz, now()), uid);

  perform private.apply_to_schedule(d.id, amount);
  if private.debt_left(d.id) <= 0 then
    update public.debts set status = 'paid' where id = d.id;
  end if;
  return doc;
end;
$$;

create index refund_lines_sale_line_idx
  on public.refund_lines (org_id, sale_line_id);
create index refunds_shift_idx
  on public.refunds (org_id, shift_id) where shift_id is not null;
create index refunds_exchange_sale_idx
  on public.refunds (org_id, exchange_sale_id)
  where exchange_sale_id is not null;
create index debt_payments_shift_idx
  on public.debt_payments (org_id, shift_id) where shift_id is not null;
create index expenses_shift_idx
  on public.expenses (org_id, shift_id) where shift_id is not null;
create index debts_sale_idx
  on public.debts (org_id, sale_id) where sale_id is not null;
create index payments_debt_idx
  on public.payments (org_id, debt_id) where debt_id is not null;
create index sale_lines_variant_idx
  on public.sale_lines (org_id, variant_id);
