-- Закупка в долларах по курсу.
--
-- Приход хранит закупку в валюте поставщика (USD) и курс партии: так видно,
-- сколько реально заплачено. Прибыль же считается в валюте чека, поэтому
-- себестоимость строки чека переводится в неё по курсу партии телефона,
-- а для штучного товара — по последнему курсу организации.

-- Курс партии становится курсом организации: следующий приход и пересчёт
-- прибыли возьмут его по умолчанию.
create function private.on_receipt_rate()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.fx_rate_micros is not null and new.currency <> 'KGS' then
    insert into public.fx_rates
      (org_id, from_currency, to_currency, rate_micros, created_by)
    values (new.org_id, new.currency, 'KGS', new.fx_rate_micros, new.created_by);
  end if;
  return new;
end;
$$;

create trigger receipt_rate
  after insert on public.receipts
  for each row execute function private.on_receipt_rate();

-- Последний курс организации из одной валюты в другую.
create function private.latest_rate(p_org uuid, p_from text, p_to text)
returns bigint
language sql
stable
security definer
set search_path = ''
as $$
  select rate_micros from public.fx_rates
  where org_id = p_org and from_currency = p_from and to_currency = p_to
  order by effective_at desc, created_at desc
  limit 1
$$;

-- Себестоимость строки чека — в валюте чека. Курса нет — оставляем как
-- есть: лучше честная себестоимость в долларах, чем выдуманная в сомах.
create function private.convert_sale_line_cost()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  sale_currency text;
  unit uuid;
  rate bigint;
begin
  if new.unit_cost_minor is null or new.currency is null then
    return new;
  end if;
  select s.currency, sl.serial_unit_id into sale_currency, unit
  from public.sale_lines sl
  join public.sales s on s.id = sl.sale_id
  where sl.id = new.id;
  if sale_currency is null or sale_currency = new.currency then
    return new;
  end if;
  if unit is not null then
    select fx_rate_micros into rate from public.serial_unit_costs
    where id = unit and currency = new.currency;
  end if;
  if rate is null and sale_currency = 'KGS' then
    rate := private.latest_rate(new.org_id, new.currency, sale_currency);
  end if;
  if rate is not null then
    new.unit_cost_minor := round(new.unit_cost_minor::numeric * rate / 1000000);
    new.currency := sale_currency;
  end if;
  return new;
end;
$$;

create trigger convert_sale_line_cost
  before insert on public.sale_line_costs
  for each row execute function private.convert_sale_line_cost();

-- Уже записанные строки в долларах (демо-данные, ранние продажи).
update public.sale_line_costs c
set unit_cost_minor = round(c.unit_cost_minor::numeric * r.rate / 1000000),
    currency = 'KGS'
from (
  select c2.id,
         coalesce(
           (select u.fx_rate_micros from public.sale_lines sl
            join public.serial_unit_costs u on u.id = sl.serial_unit_id
            where sl.id = c2.id and u.currency = c2.currency),
           private.latest_rate(c2.org_id, c2.currency, 'KGS')
         ) as rate
  from public.sale_line_costs c2
  join public.sale_lines sl2 on sl2.id = c2.id
  join public.sales s2 on s2.id = sl2.sale_id
  where c2.currency is not null and c2.currency <> s2.currency
    and s2.currency = 'KGS'
) r
where c.id = r.id and r.rate is not null;
