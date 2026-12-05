-- Документы одним вызовом: приход, продажа, оплата долга.
--
-- Устройство пишет документ у себя (офлайн, мгновенно) и кладёт его целиком
-- в очередь отправки. Сервер принимает документ атомарно: чек без строк,
-- строка без движения склада или оплата без чека появиться не могут.
-- Повтор того же документа (обрыв связи после записи) ничего не меняет:
-- id документа создаёт устройство.

-- Доступ к точке: владелец и администратор — все точки, продавец — свои.
create function private.require_location(p_location uuid)
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  org uuid;
begin
  if auth.uid() is null then
    raise exception 'Нужен вход' using errcode = '42501';
  end if;
  if p_location is null
     or p_location not in (select private.user_location_ids()) then
    raise exception 'Нет доступа к точке' using errcode = '42501';
  end if;
  select l.org_id into org from public.locations l where l.id = p_location;
  return org;
end;
$$;

revoke execute on function private.require_location(uuid) from public;

-- -------------------------------------------------------------------------
-- Приход
-- -------------------------------------------------------------------------

-- p: {id, location_id, currency?, fx_rate_micros?, note?, lines: [
--   {id, variant_id, qty?, unit_cost_minor?,
--    serial?: {id, imei1?, imei2?, serial_number?, condition?, battery_pct?}}
-- ]}
-- Закупочную цену записываем только от владельца и администратора с правом
-- на финансы: продавец закупку не видит и не вводит.
create function public.post_receipt(p jsonb)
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
  can_cost := org in (select private.finance_org_ids());

  insert into public.receipts
    (id, org_id, location_id, status, currency, fx_rate_micros, note,
     posted_at, created_by)
  values
    (doc, org, loc, 'posted', cur, fx, p ->> 'note', now(), uid);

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
-- Продажа
-- -------------------------------------------------------------------------

-- p: {id, location_id, shift_id?, completed_at?, note?, currency?,
--   customer?: {id, name, phone?},
--   lines: [{id, variant_id, serial_unit_id?, qty, unit_price_minor,
--            discount_minor?}],
--   trade_in?: {id, variant_id, serial_unit_id, imei?, condition?,
--               battery_pct?, valuation_minor},
--   debt?: {id, kind, principal_minor, due_date?,
--           schedule?: [{seq, due_date, amount_minor}]},
--   payments: [{id, method, amount_minor}]}
create function public.post_sale(p jsonb)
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
  at timestamptz := coalesce((p ->> 'completed_at')::timestamptz, now());
  customer uuid;
  line jsonb;
  pay jsonb;
  item jsonb;
  n integer;
  line_total bigint;
  subtotal bigint := 0;
  paid bigint := 0;
  trade uuid;
  debt uuid;
begin
  org := private.require_location(loc);
  if exists (select 1 from public.sales where id = doc) then
    return doc;
  end if;
  if jsonb_array_length(coalesce(p -> 'lines', '[]')) = 0 then
    raise exception 'empty_sale' using errcode = 'P0001';
  end if;

  if p ? 'customer' then
    customer := (p -> 'customer' ->> 'id')::uuid;
    insert into public.contacts (id, org_id, kind, name, phone, created_by)
    values (
      customer, org, 'customer', btrim(p -> 'customer' ->> 'name'),
      nullif(btrim(p -> 'customer' ->> 'phone'), ''), uid
    )
    on conflict (id) do nothing;
  end if;

  for line in select * from jsonb_array_elements(p -> 'lines') loop
    n := (line ->> 'qty')::integer;
    subtotal := subtotal + (line ->> 'unit_price_minor')::bigint * n
      - coalesce((line ->> 'discount_minor')::bigint, 0);
  end loop;

  insert into public.sales
    (id, org_id, location_id, shift_id, customer_id, seller_id, status,
     currency, subtotal_minor, discount_minor, total_minor, completed_at,
     note, created_by, created_at)
  values
    (doc, org, loc, (p ->> 'shift_id')::uuid, customer, uid, 'completed',
     cur, subtotal, 0, subtotal, at, p ->> 'note', uid, at);

  for line in select * from jsonb_array_elements(p -> 'lines') loop
    n := (line ->> 'qty')::integer;
    line_total := (line ->> 'unit_price_minor')::bigint * n
      - coalesce((line ->> 'discount_minor')::bigint, 0);
    insert into public.sale_lines
      (id, org_id, sale_id, variant_id, serial_unit_id, qty, currency,
       unit_price_minor, discount_minor, total_minor)
    values
      ((line ->> 'id')::uuid, org, doc, (line ->> 'variant_id')::uuid,
       (line ->> 'serial_unit_id')::uuid, n, cur,
       (line ->> 'unit_price_minor')::bigint,
       coalesce((line ->> 'discount_minor')::bigint, 0), line_total);
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (org, loc, (line ->> 'variant_id')::uuid,
       (line ->> 'serial_unit_id')::uuid, -n, 'sale', 'sale', doc, uid);
    if line ->> 'serial_unit_id' is not null then
      -- Если единицу уже продали с другого устройства, статус всё равно
      -- «продан»: тревогу владельцу поднимает триггер строки чека.
      update public.serial_units
      set status = 'sold', sold_at = at
      where id = (line ->> 'serial_unit_id')::uuid and org_id = org;
    end if;
  end loop;

  if p ? 'trade_in' then
    item := p -> 'trade_in';
    trade := (item ->> 'id')::uuid;
    insert into public.serial_units
      (id, org_id, variant_id, location_id, imei1, condition, battery_pct,
       status, created_by)
    values
      ((item ->> 'serial_unit_id')::uuid, org, (item ->> 'variant_id')::uuid,
       loc, nullif(item ->> 'imei', ''), coalesce(item ->> 'condition', 'used'),
       (item ->> 'battery_pct')::smallint, 'in_stock', uid);
    insert into public.trade_ins
      (id, org_id, location_id, sale_id, customer_id, variant_id,
       serial_unit_id, imei, condition, battery_pct, valuation_minor,
       currency, created_by)
    values
      (trade, org, loc, doc, customer, (item ->> 'variant_id')::uuid,
       (item ->> 'serial_unit_id')::uuid, nullif(item ->> 'imei', ''),
       coalesce(item ->> 'condition', 'used'),
       (item ->> 'battery_pct')::smallint,
       (item ->> 'valuation_minor')::bigint, cur, uid);
    insert into public.stock_movements
      (org_id, location_id, variant_id, serial_unit_id, qty, movement_type,
       doc_type, doc_id, created_by)
    values
      (org, loc, (item ->> 'variant_id')::uuid,
       (item ->> 'serial_unit_id')::uuid, 1, 'trade_in', 'trade_in', trade, uid);
  end if;

  if p ? 'debt' then
    item := p -> 'debt';
    if customer is null then
      raise exception 'debt_without_customer' using errcode = 'P0001';
    end if;
    debt := (item ->> 'id')::uuid;
    insert into public.debts
      (id, org_id, contact_id, sale_id, location_id, kind, principal_minor,
       currency, due_date, created_by)
    values
      (debt, org, customer, doc, loc, coalesce(item ->> 'kind', 'debt'),
       (item ->> 'principal_minor')::bigint, cur,
       (item ->> 'due_date')::date, uid);
    insert into public.installment_schedule
      (org_id, debt_id, seq, due_date, amount_minor)
    select org, debt, (s ->> 'seq')::smallint, (s ->> 'due_date')::date,
           (s ->> 'amount_minor')::bigint
    from jsonb_array_elements(coalesce(item -> 'schedule', '[]')) as s;
  end if;

  for pay in select * from jsonb_array_elements(coalesce(p -> 'payments', '[]'))
  loop
    insert into public.payments
      (id, org_id, sale_id, method, amount_minor, currency, debt_id,
       trade_in_id, created_by)
    values
      ((pay ->> 'id')::uuid, org, doc, pay ->> 'method',
       (pay ->> 'amount_minor')::bigint, cur,
       case when pay ->> 'method' = 'debt' then debt end,
       case when pay ->> 'method' = 'trade_in' then trade end,
       uid);
    paid := paid + (pay ->> 'amount_minor')::bigint;
  end loop;

  -- Деньги сходятся до тыйына: иначе чек не принимаем вовсе.
  if paid <> subtotal then
    raise exception 'payments_mismatch' using errcode = 'P0001';
  end if;
  return doc;
end;
$$;

-- -------------------------------------------------------------------------
-- Оплата долга
-- -------------------------------------------------------------------------

-- p: {id, debt_id, method, amount_minor, shift_id?, paid_at?}
create function public.pay_debt(p jsonb)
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
  left_to_apply bigint;
  step record;
  apply bigint;
  total_paid bigint;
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

  -- Платёж гасит график рассрочки по порядку.
  left_to_apply := amount;
  for step in
    select id, amount_minor - paid_minor as rest
    from public.installment_schedule
    where debt_id = d.id and paid_minor < amount_minor
    order by seq
  loop
    exit when left_to_apply <= 0;
    apply := least(step.rest, left_to_apply);
    update public.installment_schedule
    set paid_minor = paid_minor + apply
    where id = step.id;
    left_to_apply := left_to_apply - apply;
  end loop;

  select coalesce(sum(amount_minor), 0) into total_paid
  from public.debt_payments where debt_id = d.id;
  if total_paid >= d.principal_minor then
    update public.debts set status = 'paid' where id = d.id;
  end if;
  return doc;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array['post_receipt', 'post_sale', 'pay_debt'] loop
    execute format('revoke execute on function public.%I(jsonb) from public, anon', f);
    execute format('grant execute on function public.%I(jsonb) to authenticated', f);
  end loop;
end;
$$;
