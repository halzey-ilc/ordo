-- Торг в две стороны (F-10, F-17): покупатель просит у магазина цену ниже,
-- магазин уступает, держит свою или отвечает средней.

alter table public.bargain_offers
  -- Сколько просит покупатель. null — ничего не просит или ему ответили.
  add column buyer_price_minor bigint check (buyer_price_minor > 0),
  -- Просьб за весь торг: бесконечно давить на продавца нельзя.
  add column buyer_asks smallint not null default 0;

-- p: {offer_id, price_minor}. Просьба покупателя: цена магазина остаётся в
-- силе, забрать по ней можно в любой момент.
create function public.torg_ask_price(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := private.require_user();
  price bigint := (p ->> 'price_minor')::bigint;
  o public.bargain_offers;
  r public.bargain_requests;
begin
  select o2.* into o from public.bargain_offers o2
  join public.bargain_requests r2 on r2.id = o2.request_id
  where o2.id = (p ->> 'offer_id')::uuid and r2.buyer_id = uid
    and o2.status in ('offered', 'countered')
  for update of o2;
  if o.id is null then
    raise exception 'offer_not_found' using errcode = 'P0001';
  end if;
  select * into r from public.bargain_requests where id = o.request_id;
  if r.status <> 'open' or r.expires_at <= now() then
    raise exception 'request_closed' using errcode = 'P0001';
  end if;
  -- В trade-in покупатель — продавец: он просит дороже.
  if price is null or price <= 0
     or (r.kind = 'buy' and price >= o.price_minor)
     or (r.kind = 'trade_in' and price <= o.price_minor) then
    raise exception 'invalid_price' using errcode = 'P0001';
  end if;
  if o.buyer_asks >= 5 then
    raise exception 'too_many_asks' using errcode = 'P0001';
  end if;
  update public.bargain_offers
  set status = 'countered', buyer_price_minor = price,
      buyer_asks = buyer_asks + 1, updated_at = now()
  where id = o.id;
end;
$$;

-- Ответ магазина снимает просьбу. Минимальную цену продавца проверяем и по
-- товару прежнего предложения: раньше без variant_id проверки не было.
create or replace function public.torg_make_offer(p jsonb)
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
  mine public.bargain_offers;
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
  select * into mine from public.bargain_offers
  where request_id = r.id and org_id = org;
  -- Цену выше порога владельца отпускает только владелец.
  if mine.status = 'suggested'
     and org not in (select private.manager_org_ids()) then
    raise exception 'Только владелец или администратор' using errcode = '42501';
  end if;
  if p ? 'variant_id' or mine.variant_id is not null then
    select * into v from public.product_variants
    where id = coalesce((p ->> 'variant_id')::uuid, mine.variant_id)
      and org_id = org;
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
        -- Подарок не пропадает, если про него в ответе не сказали.
        perk = case when p ? 'perk' then excluded.perk
                    else bargain_offers.perk end,
        by_agent = false,
        status = 'offered',
        buyer_price_minor = null,
        updated_at = now()
  returning id into offer;
  return offer;
end;
$$;

-- Предложения для покупателя: + его просьба и цена на ценнике магазина.
drop function public.torg_offers(uuid);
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
  updated_at timestamptz,
  buyer_price_minor bigint,
  list_price_minor bigint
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
           o.status, o.updated_at, o.buyer_price_minor, v.sale_price_minor
    from public.bargain_offers o
    join public.organizations org on org.id = o.org_id
    left join public.locations l on l.id = o.location_id
    left join public.product_variants v on v.id = o.variant_id
    left join public.products p on p.id = v.product_id
    where o.request_id = p_request and o.status <> 'suggested'
    order by case when r.kind = 'trade_in' then -o.price_minor
                  else o.price_minor end;
end;
$$;

-- Запросы для магазина: + просьба покупателя и товар, который есть на полке,
-- даже если агент молчит. Закупки здесь нет, минимальную цену продавец и так
-- видит на кассе.
drop function public.torg_open_requests(uuid);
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
  best_price_minor bigint,
  my_by_agent boolean,
  my_perk text,
  my_product text,
  buyer_price_minor bigint,
  variant_id uuid,
  location_id uuid,
  sale_price_minor bigint,
  min_price_minor bigint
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
            from public.bargain_offers o
            where o.request_id = r.id and o.status <> 'suggested'),
           mine.by_agent, mine.perk,
           concat_ws(' ', p.name, nullif(v.name, '')),
           mine.buyer_price_minor, v.id,
           coalesce(mine.location_id, pick.location_id),
           v.sale_price_minor, v.min_price_minor
    from public.bargain_requests r
    left join public.bargain_offers mine
      on mine.request_id = r.id and mine.org_id = p_org
    left join lateral private.agent_pick(p_org, r.query ->> 'model') pick
      on mine.variant_id is null and r.kind = 'buy' and r.status = 'open'
         and nullif(btrim(r.query ->> 'model'), '') is not null
    left join public.product_variants v
      on v.id = coalesce(mine.variant_id, pick.variant_id)
    left join public.products p on p.id = v.product_id
    where r.buyer_id is not null
      and (r.status = 'open' and r.expires_at > now()
           or mine.id is not null and r.created_at > now() - interval '7 days')
    order by mine.status is not distinct from 'countered' desc,
             r.created_at desc
    limit 100;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'torg_ask_price(jsonb)',
    'torg_offers(uuid)',
    'torg_open_requests(uuid)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;
