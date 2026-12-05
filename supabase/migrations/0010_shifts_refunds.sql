-- Смены, возвраты по чеку и расходы: документы одним вызовом, как приход
-- и продажа в 0008. Устройство записывает документ у себя и отправляет
-- целиком; повтор того же документа ничего не меняет.

-- -------------------------------------------------------------------------
-- Смены
-- -------------------------------------------------------------------------

-- Сколько наличных должно быть в кассе смены: размен на начало, плюс
-- наличные продаж и платежей по долгам, минус возвраты наличными и
-- расходы из кассы.
create function private.shift_expected_cash(p_shift uuid)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select s.opening_cash_minor
    + coalesce((select sum(p.amount_minor) from public.payments p
                join public.sales sa on sa.id = p.sale_id
                where sa.shift_id = s.id and sa.status = 'completed'
                  and p.method = 'cash'), 0)
    + coalesce((select sum(d.amount_minor) from public.debt_payments d
                where d.shift_id = s.id and d.method = 'cash'), 0)
    - coalesce((select sum(r.amount_minor) from public.refunds r
                where r.shift_id = s.id and r.method = 'cash'), 0)
    - coalesce((select sum(e.amount_minor) from public.expenses e
                where e.shift_id = s.id), 0)
  from public.shifts s
  where s.id = p_shift
$$;

-- p: {id, location_id, opening_cash_minor, opened_at?}
create function public.post_shift_open(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  doc uuid := (p ->> 'id')::uuid;
  loc uuid := (p ->> 'location_id')::uuid;
  org uuid;
begin
  org := private.require_location(loc);
  if exists (select 1 from public.shifts where id = doc) then
    return doc;
  end if;
  insert into public.shifts
    (id, org_id, location_id, status, opening_cash_minor, opened_by,
     opened_at)
  values
    (doc, org, loc, 'open', coalesce((p ->> 'opening_cash_minor')::bigint, 0),
     auth.uid(), coalesce((p ->> 'opened_at')::timestamptz, now()));
  return doc;
end;
$$;

-- p: {id, counted_cash_minor, closed_at?}
-- Ожидаемую сумму сервер считает сам. Расхождение — тревога владельцу.
create function public.post_shift_close(p jsonb)
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  s public.shifts;
  expected bigint;
  counted bigint := (p ->> 'counted_cash_minor')::bigint;
begin
  select * into s from public.shifts where id = (p ->> 'id')::uuid for update;
  if s.id is null then
    raise exception 'shift_not_found' using errcode = 'P0001';
  end if;
  perform private.require_location(s.location_id);
  if s.status = 'closed' then
    return s.expected_cash_minor;
  end if;
  expected := private.shift_expected_cash(s.id);
  update public.shifts
  set status = 'closed',
      counted_cash_minor = counted,
      expected_cash_minor = expected,
      closed_by = auth.uid(),
      closed_at = coalesce((p ->> 'closed_at')::timestamptz, now())
  where id = s.id;
  if counted is distinct from expected then
    insert into public.alerts (org_id, kind, severity, entity, entity_id, payload)
    values (
      s.org_id, 'cash_mismatch',
      case when abs(coalesce(counted, 0) - expected) >= 100000
           then 'critical' else 'warning' end,
      'shifts', s.id,
      jsonb_build_object('expected', expected, 'counted', counted,
                         'closed_by', auth.uid())
    );
  end if;
  return expected;
end;
$$;

-- -------------------------------------------------------------------------
-- Возврат по чеку
-- -------------------------------------------------------------------------

-- p: {id, sale_id, shift_id?, kind?, reason?, method,
--     lines: [{id, sale_line_id, qty}]}
-- Сумма строки — пропорционально цене в чеке после скидки. Телефон
-- возвращается на склад, остаток — обратным движением.
create function public.post_refund(p jsonb)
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
  line jsonb;
  n integer;
  already integer;
  part bigint;
  total bigint := 0;
begin
  select * into sa from public.sales where id = (p ->> 'sale_id')::uuid;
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
    select coalesce(sum(rl.qty), 0) into already
    from public.refund_lines rl where rl.sale_line_id = sl.id;
    if n is null or n < 1 or already + n > sl.qty then
      raise exception 'refund_too_many' using errcode = 'P0001';
    end if;
    part := sl.total_minor * n / sl.qty;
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

  update public.refunds set amount_minor = total where id = doc;
  return total;
end;
$$;

-- -------------------------------------------------------------------------
-- Расходы
-- -------------------------------------------------------------------------

-- p: {id, location_id, shift_id?, category, amount_minor, note?, spent_at?}
-- Продавец тоже может записать расход из кассы смены (такси, вода);
-- список расходов видит только владелец.
create function public.post_expense(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  doc uuid := (p ->> 'id')::uuid;
  loc uuid := (p ->> 'location_id')::uuid;
  org uuid;
begin
  org := private.require_location(loc);
  if exists (select 1 from public.expenses where id = doc) then
    return doc;
  end if;
  insert into public.expenses
    (id, org_id, location_id, shift_id, category, amount_minor, note,
     spent_at, created_by)
  values
    (doc, org, loc, (p ->> 'shift_id')::uuid, p ->> 'category',
     (p ->> 'amount_minor')::bigint, nullif(btrim(p ->> 'note'), ''),
     coalesce((p ->> 'spent_at')::timestamptz, now()), auth.uid());
  return doc;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'post_shift_open', 'post_shift_close', 'post_refund', 'post_expense'
  ] loop
    execute format('revoke execute on function public.%I(jsonb) from public, anon', f);
    execute format('grant execute on function public.%I(jsonb) to authenticated', f);
  end loop;
end;
$$;
