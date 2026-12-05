-- Релиз 4: Ordo Market (витрина и брони), Ordo Торг (магазины торгуются
-- за запрос покупателя), паспорт вещи по IMEI.
--
-- Покупатель — любой вошедший пользователь, даже без магазина. Таблицы
-- остаются закрытыми RLS: покупатель и магазин работают только через
-- функции ниже, поэтому покупатель никогда не видит закупку, минимальную
-- цену и данные других покупателей.
--
-- Витрина не хранит своих цен и остатков: товар виден, пока он лежит на
-- складе точки. Продали на кассе — товар исчезает с маркета сам.

-- -------------------------------------------------------------------------
-- Настройки витрины и агента магазина
-- -------------------------------------------------------------------------

create table public.market_settings (
  org_id uuid primary key references public.organizations (id),
  showcase_enabled boolean not null default false,
  -- Агент сам отвечает на запросы Торга в пределах правил владельца.
  agent_enabled boolean not null default false,
  max_discount_pct smallint not null default 3
    check (max_discount_pct between 0 and 30),
  -- Подарок вместо скидки, например «чехол в подарок».
  gift text check (gift is null or length(btrim(gift)) between 1 and 100),
  updated_at timestamptz not null default now()
);
alter table public.market_settings enable row level security;
create trigger market_settings_updated_at
  before update on public.market_settings
  for each row execute function private.set_updated_at();

-- -------------------------------------------------------------------------
-- Брони с маркета: заложенная таблица online_orders получает покупателя
-- -------------------------------------------------------------------------

alter table public.online_orders
  add column buyer_id uuid references auth.users (id),
  add column variant_id uuid,
  add column location_id uuid,
  add column serial_unit_id uuid,
  add column offer_id uuid,
  -- Четыре цифры, которые покупатель показывает продавцу.
  add column code text,
  add column completed_at timestamptz,
  add foreign key (org_id, variant_id)
    references public.product_variants (org_id, id),
  add foreign key (org_id, location_id)
    references public.locations (org_id, id),
  add foreign key (org_id, serial_unit_id)
    references public.serial_units (org_id, id);
alter table public.online_orders
  drop constraint online_orders_status_check,
  add constraint online_orders_status_check
    check (status in ('new', 'ready', 'completed', 'cancelled'));
create index online_orders_buyer on public.online_orders (buyer_id);
create index online_orders_org on public.online_orders (org_id, status);

-- -------------------------------------------------------------------------
-- Торг: запрос покупателя и предложения магазинов
-- -------------------------------------------------------------------------

alter table public.bargain_requests
  alter column org_id drop not null,
  add column buyer_id uuid references auth.users (id),
  -- Как покупатель сказал: «iPhone 15, до 62 тысяч, нужен сегодня».
  add column text text check (text is null or length(text) <= 500),
  add column kind text not null default 'buy'
    check (kind in ('buy', 'trade_in')),
  add column expires_at timestamptz;
create index bargain_requests_open on public.bargain_requests (status, created_at);

alter table public.bargain_offers
  add column variant_id uuid,
  add column location_id uuid,
  add column perk text check (perk is null or length(perk) <= 100),
  add column by_agent boolean not null default false,
  add unique (request_id, org_id);

-- -------------------------------------------------------------------------
-- Общее
-- -------------------------------------------------------------------------

create function private.require_user()
returns uuid
language plpgsql
stable
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Нужен вход' using errcode = '42501';
  end if;
  return auth.uid();
end;
$$;

create function private.require_member(p_org uuid)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform private.require_user();
  if p_org is null or p_org not in (select private.user_org_ids()) then
    raise exception 'Нет доступа к магазину' using errcode = '42501';
  end if;
end;
$$;

-- Совпадают ли все слова запроса с названием товара.
create function private.matches_words(p_haystack text, p_query text)
returns boolean
language sql
immutable
set search_path = ''
as $$
  select coalesce(bool_and(position(w in lower(p_haystack)) > 0), true)
  from unnest(regexp_split_to_array(lower(btrim(coalesce(p_query, ''))), '\s+')) as w
  where w <> ''
$$;

-- Товары витрин: всё, что лежит в точках магазинов с включённой витриной.
create function public.market_search(
  p_query text default '',
  p_org uuid default null,
  p_limit integer default 100
)
returns table (
  variant_id uuid,
  org_id uuid,
  shop_name text,
  location_id uuid,
  location_name text,
  location_address text,
  product_name text,
  variant_name text,
  brand text,
  is_serial boolean,
  price_minor bigint,
  currency text,
  qty integer,
  warranty_months smallint
)
language sql
stable
security definer
set search_path = ''
as $$
  select v.id, o.id, o.name, l.id, l.name, l.address, p.name, v.name, p.brand,
         p.tracking = 'serial', v.sale_price_minor, v.price_currency, b.qty,
         v.warranty_months
  from public.stock_balances b
  join public.product_variants v on v.id = b.variant_id
  join public.products p on p.id = v.product_id
  join public.locations l on l.id = b.location_id
  join public.organizations o on o.id = b.org_id
  join public.market_settings s on s.org_id = o.id and s.showcase_enabled
  where auth.uid() is not null
    and b.qty > 0
    and l.is_active
    and v.archived_at is null
    and p.archived_at is null
    and (p_org is null or o.id = p_org)
    and private.matches_words(
      p.name || ' ' || coalesce(v.name, '') || ' ' || coalesce(p.brand, ''),
      p_query
    )
  order by v.sale_price_minor, o.name
  limit least(greatest(coalesce(p_limit, 100), 1), 500)
$$;

-- -------------------------------------------------------------------------
-- Брони
-- -------------------------------------------------------------------------

-- p: {id, variant_id, location_id, offer_id?}
create function public.market_place_order(p jsonb)
returns table (id uuid, code text, status text, total_minor bigint)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  uid uuid := private.require_user();
  doc uuid := (p ->> 'id')::uuid;
  v public.product_variants;
  loc uuid := (p ->> 'location_id')::uuid;
  price bigint;
  offer public.bargain_offers;
  new_code text;
begin
  if exists (select 1 from public.online_orders o where o.id = doc) then
    return query
      select o.id, o.code, o.status, o.total_minor from public.online_orders o
      where o.id = doc and o.buyer_id = uid;
    return;
  end if;

  select * into v from public.product_variants pv
  where pv.id = (p ->> 'variant_id')::uuid and pv.archived_at is null;
  if v.id is null or not exists (
    select 1 from public.stock_balances b
    join public.market_settings s on s.org_id = b.org_id and s.showcase_enabled
    where b.variant_id = v.id and b.location_id = loc and b.qty > 0
  ) then
    raise exception 'not_available' using errcode = 'P0001';
  end if;

  price := v.sale_price_minor;
  if p ? 'offer_id' then
    select o.* into offer from public.bargain_offers o
    join public.bargain_requests r on r.id = o.request_id
    where o.id = (p ->> 'offer_id')::uuid and r.buyer_id = uid
      and o.org_id = v.org_id;
    if offer.id is null then
      raise exception 'offer_not_found' using errcode = 'P0001';
    end if;
    price := offer.price_minor;
    update public.bargain_offers set status = 'accepted' where id = offer.id;
    update public.bargain_requests set status = 'accepted'
    where id = offer.request_id;
  end if;

  new_code := lpad((floor(random() * 10000))::integer::text, 4, '0');
  insert into public.online_orders
    (id, org_id, buyer_id, variant_id, location_id, offer_id, status,
     total_minor, currency, code)
  values
    (doc, v.org_id, uid, v.id, loc, offer.id, 'new', price, v.price_currency,
     new_code);
  return query select doc, new_code, 'new'::text, price;
end;
$$;

create function public.market_my_orders()
returns table (
  id uuid,
  status text,
  code text,
  total_minor bigint,
  currency text,
  created_at timestamptz,
  completed_at timestamptz,
  shop_name text,
  location_name text,
  location_address text,
  product_name text,
  variant_name text,
  warranty_months smallint,
  imei text
)
language sql
stable
security definer
set search_path = ''
as $$
  select o.id, o.status, o.code, o.total_minor, o.currency, o.created_at,
         o.completed_at, org.name, l.name, l.address, p.name, v.name,
         v.warranty_months, su.imei1
  from public.online_orders o
  join public.organizations org on org.id = o.org_id
  join public.product_variants v on v.id = o.variant_id
  join public.products p on p.id = v.product_id
  left join public.locations l on l.id = o.location_id
  left join public.serial_units su on su.id = o.serial_unit_id
  where o.buyer_id = auth.uid()
  order by o.created_at desc
$$;

create function public.market_shop_orders(p_org uuid)
returns table (
  id uuid,
  status text,
  code text,
  total_minor bigint,
  currency text,
  created_at timestamptz,
  buyer_phone text,
  location_id uuid,
  location_name text,
  variant_id uuid,
  product_name text,
  variant_name text,
  is_serial boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_member(p_org);
  return query
    select o.id, o.status, o.code, o.total_minor, o.currency, o.created_at,
           u.phone::text, l.id, l.name, v.id, p.name, v.name,
           p.tracking = 'serial'
    from public.online_orders o
    join public.product_variants v on v.id = o.variant_id
    join public.products p on p.id = v.product_id
    left join public.locations l on l.id = o.location_id
    left join auth.users u on u.id = o.buyer_id
    where o.org_id = p_org
      and (o.status in ('new', 'ready')
           or o.created_at > now() - interval '7 days')
    order by o.created_at desc;
end;
$$;

-- Магазин: «собрали» (ready), «выдали» (completed) или «отменили».
-- Покупатель может только отменить свою бронь, пока её не выдали.
create function public.market_set_order_status(
  p_id uuid,
  p_status text,
  p_serial_unit_id uuid default null
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := private.require_user();
  o public.online_orders;
begin
  select * into o from public.online_orders where id = p_id for update;
  if o.id is null then
    raise exception 'order_not_found' using errcode = 'P0001';
  end if;
  if o.status in ('completed', 'cancelled') then
    if o.status = p_status then return; end if;
    raise exception 'order_closed' using errcode = 'P0001';
  end if;
  if o.buyer_id = uid and p_status = 'cancelled' then
    update public.online_orders set status = 'cancelled' where id = p_id;
    return;
  end if;
  perform private.require_member(o.org_id);
  if p_status not in ('ready', 'completed', 'cancelled') then
    raise exception 'invalid_status' using errcode = 'P0001';
  end if;
  if p_serial_unit_id is not null and not exists (
    select 1 from public.serial_units
    where id = p_serial_unit_id and org_id = o.org_id
      and variant_id = o.variant_id
  ) then
    raise exception 'unit_mismatch' using errcode = 'P0001';
  end if;
  update public.online_orders
  set status = p_status,
      serial_unit_id = coalesce(p_serial_unit_id, serial_unit_id),
      completed_at = case when p_status = 'completed' then now() end
  where id = p_id;
end;
$$;

-- -------------------------------------------------------------------------
-- Торг
-- -------------------------------------------------------------------------

-- Агент магазина: лучшая цена, которую разрешил владелец. Никогда ниже
-- минимальной цены; цена округляется вниз до 100 сом.
create function private.agent_price(p_sale bigint, p_min bigint, p_pct smallint)
returns bigint
language sql
immutable
set search_path = ''
as $$
  select greatest(p_min, (p_sale * (100 - p_pct) / 100) / 10000 * 10000)
$$;

-- p: {id, text, kind, model?, budget_minor?, when?, trade_in?}
create function public.torg_create_request(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := private.require_user();
  doc uuid := (p ->> 'id')::uuid;
  model text := nullif(btrim(p ->> 'model'), '');
  kind text := coalesce(p ->> 'kind', 'buy');
begin
  if exists (select 1 from public.bargain_requests where id = doc) then
    return doc;
  end if;
  if coalesce(btrim(p ->> 'text'), '') = '' and model is null then
    raise exception 'empty_request' using errcode = 'P0001';
  end if;
  insert into public.bargain_requests
    (id, buyer_id, text, kind, query, target_price_minor, status, expires_at)
  values
    (doc, uid, left(p ->> 'text', 500), kind, p - 'id',
     (p ->> 'budget_minor')::bigint, 'open', now() + interval '48 hours');

  -- Агенты отвечают сразу: самый дешёвый подходящий товар в наличии.
  if kind = 'buy' and model is not null then
    insert into public.bargain_offers
      (request_id, org_id, variant_id, location_id, price_minor, currency,
       perk, by_agent)
    select distinct on (b.org_id)
           doc, b.org_id, v.id, b.location_id,
           private.agent_price(v.sale_price_minor, v.min_price_minor,
                               s.max_discount_pct),
           v.price_currency, s.gift, true
    from public.stock_balances b
    join public.market_settings s
      on s.org_id = b.org_id and s.showcase_enabled and s.agent_enabled
    join public.product_variants v on v.id = b.variant_id
    join public.products p on p.id = v.product_id
    where b.qty > 0 and v.archived_at is null and p.archived_at is null
      and private.matches_words(p.name || ' ' || coalesce(v.name, ''), model)
    -- «iPhone 15» — это телефон, а не «Чехол для iPhone 15»: сначала товары,
    -- название которых начинается с модели.
    order by b.org_id,
             lower(p.name) like lower(split_part(model, ' ', 1)) || '%' desc,
             v.sale_price_minor
    on conflict (request_id, org_id) do nothing;
  end if;
  return doc;
end;
$$;

create function public.torg_my_requests()
returns table (
  id uuid,
  text text,
  kind text,
  status text,
  query jsonb,
  created_at timestamptz,
  offers integer,
  best_price_minor bigint
)
language sql
stable
security definer
set search_path = ''
as $$
  select r.id, r.text, r.kind, r.status, r.query, r.created_at,
         (select count(*)::integer from public.bargain_offers o
          where o.request_id = r.id),
         (select case when r.kind = 'trade_in' then max(o.price_minor)
                      else min(o.price_minor) end
          from public.bargain_offers o where o.request_id = r.id)
  from public.bargain_requests r
  where r.buyer_id = auth.uid()
  order by r.created_at desc
  limit 50
$$;

-- Предложения по запросу покупателя: лучшее — первым.
create function public.torg_offers(p_request uuid)
returns table (
  id uuid,
  org_id uuid,
  shop_name text,
  location_id uuid,
  location_name text,
  variant_id uuid,
  product_name text,
  variant_name text,
  price_minor bigint,
  currency text,
  perk text,
  by_agent boolean,
  status text,
  updated_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  r public.bargain_requests;
begin
  select * into r from public.bargain_requests where id = p_request;
  if r.id is null or r.buyer_id is distinct from auth.uid() then
    raise exception 'request_not_found' using errcode = 'P0001';
  end if;
  return query
    select o.id, o.org_id, org.name, o.location_id, l.name, o.variant_id,
           p.name, v.name, o.price_minor, o.currency, o.perk, o.by_agent,
           o.status, o.updated_at
    from public.bargain_offers o
    join public.organizations org on org.id = o.org_id
    left join public.locations l on l.id = o.location_id
    left join public.product_variants v on v.id = o.variant_id
    left join public.products p on p.id = v.product_id
    order by case when r.kind = 'trade_in' then -o.price_minor
                  else o.price_minor end;
end;
$$;

-- Trade-in: покупатель фиксирует оценку магазина на 48 часов.
create function public.torg_accept_offer(p_offer uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := private.require_user();
  o public.bargain_offers;
begin
  select o2.* into o from public.bargain_offers o2
  join public.bargain_requests r on r.id = o2.request_id
  where o2.id = p_offer and r.buyer_id = uid;
  if o.id is null then
    raise exception 'offer_not_found' using errcode = 'P0001';
  end if;
  update public.bargain_offers set status = 'accepted' where id = o.id;
  update public.bargain_offers set status = 'rejected'
  where request_id = o.request_id and id <> o.id and status = 'offered';
  update public.bargain_requests
  set status = 'accepted', expires_at = now() + interval '48 hours'
  where id = o.request_id;
end;
$$;

-- Запросы для магазина: открытые и свежие, с нашей и лучшей ценой.
create function public.torg_open_requests(p_org uuid)
returns table (
  id uuid,
  text text,
  kind text,
  query jsonb,
  target_price_minor bigint,
  created_at timestamptz,
  status text,
  my_price_minor bigint,
  my_status text,
  best_price_minor bigint
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_member(p_org);
  return query
    select r.id, r.text, r.kind, r.query, r.target_price_minor, r.created_at,
           r.status, mine.price_minor, mine.status,
           (select case when r.kind = 'trade_in' then max(o.price_minor)
                        else min(o.price_minor) end
            from public.bargain_offers o where o.request_id = r.id)
    from public.bargain_requests r
    left join public.bargain_offers mine
      on mine.request_id = r.id and mine.org_id = p_org
    where r.buyer_id is not null
      and (r.status = 'open' and r.expires_at > now()
           or mine.id is not null and r.created_at > now() - interval '7 days')
    order by r.created_at desc
    limit 100;
end;
$$;

-- p: {request_id, org_id, price_minor, variant_id?, location_id?, perk?}
-- Продавцу нельзя ниже минимальной цены, владельцу и администратору можно.
create function public.torg_make_offer(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  org uuid := (p ->> 'org_id')::uuid;
  price bigint := (p ->> 'price_minor')::bigint;
  r public.bargain_requests;
  v public.product_variants;
  offer uuid;
begin
  perform private.require_member(org);
  select * into r from public.bargain_requests
  where id = (p ->> 'request_id')::uuid;
  if r.id is null or r.status <> 'open' or r.expires_at <= now() then
    raise exception 'request_closed' using errcode = 'P0001';
  end if;
  if price is null or price <= 0 then
    raise exception 'invalid_price' using errcode = 'P0001';
  end if;
  if p ? 'variant_id' then
    select * into v from public.product_variants
    where id = (p ->> 'variant_id')::uuid and org_id = org;
    if v.id is null then
      raise exception 'variant_not_found' using errcode = 'P0001';
    end if;
    if r.kind = 'buy' and price < v.min_price_minor
       and org not in (select private.manager_org_ids()) then
      raise exception 'below_min_price' using errcode = 'P0001';
    end if;
  end if;
  insert into public.bargain_offers
    (request_id, org_id, variant_id, location_id, price_minor, perk, by_agent)
  values
    (r.id, org, v.id, (p ->> 'location_id')::uuid, price,
     nullif(btrim(p ->> 'perk'), ''), false)
  on conflict (request_id, org_id) do update
    set price_minor = excluded.price_minor,
        variant_id = coalesce(excluded.variant_id, bargain_offers.variant_id),
        location_id = coalesce(excluded.location_id, bargain_offers.location_id),
        perk = excluded.perk,
        by_agent = false,
        status = 'offered'
  returning id into offer;
  return offer;
end;
$$;

create function public.market_get_settings(p_org uuid)
returns table (
  showcase_enabled boolean,
  agent_enabled boolean,
  max_discount_pct smallint,
  gift text,
  orders_today integer,
  sold_week integer
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
begin
  perform private.require_member(p_org);
  return query
    select coalesce(s.showcase_enabled, false), coalesce(s.agent_enabled, false),
           coalesce(s.max_discount_pct, 3::smallint), s.gift,
           (select count(*)::integer from public.online_orders o
            where o.org_id = p_org and o.created_at > now() - interval '1 day'),
           (select count(*)::integer from public.online_orders o
            where o.org_id = p_org and o.status = 'completed'
              and o.completed_at > now() - interval '7 days')
    from (select 1) as one
    left join public.market_settings s on s.org_id = p_org;
end;
$$;

-- p: {org_id, showcase_enabled, agent_enabled, max_discount_pct, gift?}
create function public.market_save_settings(p jsonb)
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
  insert into public.market_settings
    (org_id, showcase_enabled, agent_enabled, max_discount_pct, gift)
  values
    (org, coalesce((p ->> 'showcase_enabled')::boolean, false),
     coalesce((p ->> 'agent_enabled')::boolean, false),
     coalesce((p ->> 'max_discount_pct')::smallint, 3::smallint),
     nullif(btrim(p ->> 'gift'), ''))
  on conflict (org_id) do update
    set showcase_enabled = excluded.showcase_enabled,
        agent_enabled = excluded.agent_enabled,
        max_discount_pct = excluded.max_discount_pct,
        gift = excluded.gift;
end;
$$;

-- -------------------------------------------------------------------------
-- Паспорт вещи
-- -------------------------------------------------------------------------

-- История телефона по IMEI во всех магазинах Ordo: модель, когда и где
-- принят и продан, гарантия, не висит ли на нём долг. Без покупателей,
-- цен и закупки.
create function public.item_passport(p_imei text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  imei text := regexp_replace(coalesce(p_imei, ''), '\D', '', 'g');
  latest public.serial_units;
  result jsonb;
begin
  perform private.require_user();
  if not private.is_valid_imei(imei) then
    raise exception 'invalid_imei' using errcode = 'P0001';
  end if;
  select * into latest from public.serial_units
  where imei1 = imei or imei2 = imei
  order by received_at desc limit 1;
  if latest.id is null then
    return jsonb_build_object('found', false);
  end if;

  select jsonb_build_object(
    'found', true,
    'imei_masked', left(imei, 4) || '•• •••••• ' || right(imei, 4),
    'product_name', p.name,
    'variant_name', v.name,
    'condition', latest.condition,
    'battery_pct', latest.battery_pct,
    'has_open_debt', exists (
      select 1 from public.debts d
      join public.sale_lines sl on sl.sale_id = d.sale_id
      join public.serial_units su on su.id = sl.serial_unit_id
      where (su.imei1 = imei or su.imei2 = imei) and d.status = 'open'
    ),
    'warranty_until', (
      select max((s.completed_at + make_interval(months => v2.warranty_months))::date)
      from public.sale_lines sl
      join public.sales s on s.id = sl.sale_id and s.status = 'completed'
      join public.serial_units su on su.id = sl.serial_unit_id
      join public.product_variants v2 on v2.id = sl.variant_id
      where (su.imei1 = imei or su.imei2 = imei) and v2.warranty_months > 0
    ),
    'history', coalesce((
      select jsonb_agg(e order by e ->> 'at' desc)
      from (
        select jsonb_build_object(
                 'at', su.received_at, 'kind',
                 case when exists (select 1 from public.trade_ins t
                                   where t.serial_unit_id = su.id)
                      then 'trade_in' else 'received' end,
                 'shop', o.name) as e
        from public.serial_units su
        join public.organizations o on o.id = su.org_id
        where su.imei1 = imei or su.imei2 = imei
        union all
        select jsonb_build_object(
                 'at', s.completed_at, 'kind', 'sold', 'shop', o.name,
                 'warranty_months', v3.warranty_months)
        from public.sale_lines sl
        join public.sales s on s.id = sl.sale_id and s.status = 'completed'
        join public.serial_units su on su.id = sl.serial_unit_id
        join public.organizations o on o.id = s.org_id
        join public.product_variants v3 on v3.id = sl.variant_id
        where su.imei1 = imei or su.imei2 = imei
      ) as events
    ), '[]'::jsonb)
  ) into result
  from public.product_variants v
  join public.products p on p.id = v.product_id
  where v.id = latest.variant_id;
  return result;
end;
$$;

-- -------------------------------------------------------------------------
-- Права
-- -------------------------------------------------------------------------

do $$
declare
  f text;
begin
  foreach f in array array[
    'market_search(text, uuid, integer)',
    'market_place_order(jsonb)',
    'market_my_orders()',
    'market_shop_orders(uuid)',
    'market_set_order_status(uuid, text, uuid)',
    'torg_create_request(jsonb)',
    'torg_my_requests()',
    'torg_offers(uuid)',
    'torg_accept_offer(uuid)',
    'torg_open_requests(uuid)',
    'torg_make_offer(jsonb)',
    'market_get_settings(uuid)',
    'market_save_settings(jsonb)',
    'item_passport(text)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;
