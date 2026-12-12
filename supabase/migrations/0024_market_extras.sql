-- Маркет, вторая часть: история цен («цена упала», график), телефон
-- магазина для WhatsApp и звонка, скорость ответа и лента событий.

-- -------------------------------------------------------------------------
-- История цен: пишет триггер, читают только функции маркета
-- -------------------------------------------------------------------------

create table public.variant_price_log (
  id bigint generated always as identity primary key,
  org_id uuid not null,
  variant_id uuid not null,
  price_minor bigint not null,
  currency text not null,
  created_at timestamptz not null default now(),
  foreign key (org_id, variant_id)
    references public.product_variants (org_id, id) on delete cascade
);
alter table public.variant_price_log enable row level security;
create index variant_price_log_variant
  on public.variant_price_log (variant_id, created_at desc);
create index variant_price_log_created
  on public.variant_price_log (created_at desc);

create function private.log_price()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.sale_price_minor = old.sale_price_minor
     and new.price_currency = old.price_currency then
    return new;
  end if;
  insert into public.variant_price_log (org_id, variant_id, price_minor, currency)
  values (new.org_id, new.id, new.sale_price_minor, new.price_currency);
  return new;
end;
$$;
create trigger log_price after insert or update on public.product_variants
  for each row execute function private.log_price();

-- Отсчёт начинается с сегодняшних цен: прошлых у нас нет.
insert into public.variant_price_log (org_id, variant_id, price_minor, currency)
select org_id, id, sale_price_minor, price_currency from public.product_variants;

-- Цены товара у всех магазинов за 90 дней. Каталоги у магазинов свои,
-- поэтому варианты одного товара перечисляет приложение.
create function public.market_price_history(p_variants uuid[])
returns table (variant_id uuid, price_minor bigint, currency text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select h.variant_id, h.price_minor, h.currency, h.created_at
  from public.variant_price_log h
  join public.market_settings s on s.org_id = h.org_id and s.showcase_enabled
  where auth.uid() is not null
    and h.variant_id = any (p_variants[1:200])
    and h.created_at > now() - interval '90 days'
  order by h.created_at
  limit 2000
$$;

-- Лента: где цена упала и что привезли. Только витрины, только то, что
-- есть в наличии.
create function public.market_feed()
returns table (
  kind text,
  at timestamptz,
  variant_id uuid,
  shop_name text,
  product_name text,
  variant_name text,
  price_minor bigint,
  old_price_minor bigint,
  currency text,
  qty integer
)
language sql
stable
security definer
set search_path = ''
as $$
  with stock as (
    select b.variant_id, sum(b.qty)::integer as qty
    from public.stock_balances b
    join public.market_settings s on s.org_id = b.org_id and s.showcase_enabled
    where b.qty > 0
    group by b.variant_id
  ),
  steps as (
    select h.variant_id, h.price_minor, h.currency, h.created_at,
           lag(h.price_minor) over w as old_price,
           lag(h.currency) over w as old_currency,
           row_number() over (partition by h.variant_id order by h.id desc) as n
    from public.variant_price_log h
    join stock on stock.variant_id = h.variant_id
    window w as (partition by h.variant_id order by h.id)
  ),
  events as (
    select 'drop' as kind, created_at as at, variant_id, old_price, 0 as qty
    from steps
    where n = 1 and old_price > price_minor and old_currency = currency
      and created_at > now() - interval '14 days'
    union all
    select 'arrival', max(m.created_at), m.variant_id, null, sum(m.qty)::integer
    from public.stock_movements m
    join stock on stock.variant_id = m.variant_id
    where m.movement_type = 'receipt'
      and m.created_at > now() - interval '3 days'
    group by m.variant_id
    having sum(m.qty) > 0
  )
  select e.kind, e.at, e.variant_id, o.name, p.name, v.name,
         v.sale_price_minor, e.old_price, v.price_currency, e.qty
  from events e
  join public.product_variants v on v.id = e.variant_id and v.archived_at is null
  join public.products p on p.id = v.product_id and p.archived_at is null
  join public.organizations o on o.id = v.org_id
  where auth.uid() is not null
  order by e.at desc
  limit 20
$$;

-- -------------------------------------------------------------------------
-- Связь с магазином
-- -------------------------------------------------------------------------

alter table public.market_settings
  -- Номер для покупателей. Его вписывает владелец: личный номер из профиля
  -- сами не показываем.
  add column contact_phone text
    check (contact_phone is null or contact_phone ~ '^\+?[0-9]{9,15}$');

create function public.market_shop_contact(p_org uuid)
returns table (phone text, reply_minutes integer)
language sql
stable
security definer
set search_path = ''
as $$
  select s.contact_phone,
         -- Обычная скорость ответа за месяц. Мало примеров — не обещаем.
         (select case when count(*) >= 3 then
                   ceil(percentile_cont(0.5) within group (order by
                     extract(epoch from (r.at - b.created_at)) / 60))::integer
                 end
          from public.chats c
          join public.chat_messages b
            on b.chat_id = c.id and b.sender_id = c.buyer_id
          cross join lateral (
            select min(x.created_at) as at from public.chat_messages x
            where x.chat_id = c.id and x.sender_id <> c.buyer_id
              and x.created_at > b.created_at
          ) r
          where c.org_id = p_org and c.kind = 'customer'
            and b.created_at > now() - interval '30 days' and r.at is not null)
  from public.market_settings s
  where s.org_id = p_org and s.showcase_enabled and auth.uid() is not null
$$;

-- p: {org_id, phone}. Отдельно от правил агента: старое приложение,
-- сохраняя правила, номер не сотрёт.
create function public.market_set_contact(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  org uuid := (p ->> 'org_id')::uuid;
begin
  perform private.require_user();
  if org is null or org not in (select private.manager_org_ids()) then
    raise exception 'Только владелец или администратор' using errcode = '42501';
  end if;
  insert into public.market_settings (org_id, contact_phone)
  values (org, nullif(regexp_replace(p ->> 'phone', '[^0-9+]', '', 'g'), ''))
  on conflict (org_id) do update set contact_phone = excluded.contact_phone;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'market_price_history(uuid[])',
    'market_feed()',
    'market_shop_contact(uuid)',
    'market_set_contact(jsonb)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;
