-- Обмен по чеку: покупатель возвращает товар и сразу берёт другой.
--
-- Один документ: возврат вида exchange и новая продажа. Сумма возврата
-- не выдаётся деньгами, а засчитывается в новый чек платежом exchange.
-- Новый товар дешевле — разницу отдают (change_minor способом
-- change_method), дороже — покупатель доплачивает обычными платежами.

alter table public.payments drop constraint payments_method_check;
alter table public.payments add constraint payments_method_check check (
  method in ('cash', 'mbank', 'odengi', 'card', 'debt', 'trade_in', 'exchange')
);

alter table public.refunds drop constraint refunds_method_check;
alter table public.refunds add constraint refunds_method_check check (
  method in ('cash', 'mbank', 'odengi', 'card', 'debt_reduction', 'exchange')
);

alter table public.refunds
  add column exchange_sale_id uuid,
  add column change_minor bigint not null default 0 check (change_minor >= 0),
  add column change_method text
    check (change_method in ('cash', 'mbank', 'odengi', 'card')),
  add foreign key (org_id, exchange_sale_id)
    references public.sales (org_id, id),
  add check ((change_minor = 0) or (change_method is not null));

-- Зачёт обмена появляется только внутри post_exchange: прямой продажей
-- с платежом exchange товар можно было бы забрать бесплатно.
create function private.guard_exchange_payment()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.method = 'exchange'
     and coalesce(current_setting('ordo.exchange', true), '') = '' then
    raise exception 'exchange_outside_document' using errcode = 'P0001';
  end if;
  return new;
end;
$$;

create trigger payments_exchange_guard
  before insert on public.payments
  for each row execute function private.guard_exchange_payment();

-- p: {id, sale_id, shift_id?, reason?, lines: [{id, sale_line_id, qty}],
--     change_method?, sale: {как в post_sale, с платежом exchange}}
create function public.post_exchange(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  doc uuid := (p ->> 'id')::uuid;
  new_sale uuid := (p -> 'sale' ->> 'id')::uuid;
  credit bigint;
  sale_total bigint;
  used bigint;
  change bigint;
begin
  if exists (select 1 from public.refunds where id = doc) then
    return new_sale;
  end if;
  credit := public.post_refund(jsonb_build_object(
    'id', doc, 'sale_id', p -> 'sale_id', 'shift_id', p -> 'shift_id',
    'kind', 'exchange', 'method', 'exchange', 'reason', p -> 'reason',
    'lines', p -> 'lines'
  ));
  perform set_config('ordo.exchange', doc::text, true);
  perform public.post_sale(p -> 'sale');
  perform set_config('ordo.exchange', '', true);

  select total_minor into sale_total from public.sales where id = new_sale;
  select coalesce(sum(amount_minor), 0) into used
  from public.payments where sale_id = new_sale and method = 'exchange';
  if used <> least(credit, sale_total) then
    raise exception 'exchange_mismatch' using errcode = 'P0001';
  end if;
  change := credit - used;
  if change > 0 and coalesce(p ->> 'change_method', '') = '' then
    raise exception 'exchange_change_method' using errcode = 'P0001';
  end if;
  update public.refunds
  set exchange_sale_id = new_sale,
      change_minor = change,
      change_method = case when change > 0 then p ->> 'change_method' end
  where id = doc;
  return new_sale;
end;
$$;

revoke all on function public.post_exchange(jsonb) from public, anon;
grant execute on function public.post_exchange(jsonb) to authenticated;

-- Касса смены: сдача при обмене наличными тоже уходит из кассы.
create or replace function private.shift_expected_cash(p_shift uuid)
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
    - coalesce((select sum(r.change_minor) from public.refunds r
                where r.shift_id = s.id and r.change_method = 'cash'), 0)
    - coalesce((select sum(e.amount_minor) from public.expenses e
                where e.shift_id = s.id), 0)
  from public.shifts s
  where s.id = p_shift
$$;
