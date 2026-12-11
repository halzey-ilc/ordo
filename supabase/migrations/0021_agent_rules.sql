-- Правила агента Торга (F-10): минимальная маржа, скидка в сомах, подарки,
-- порог «спрашивать меня». Агент отвечает сам в этих пределах, а дорогие
-- запросы предлагает владельцу одобрить одной кнопкой.
--
-- Закупка остаётся на сервере: маржу агент считает здесь, ни покупатель,
-- ни продавец её не видят.

alter table public.market_settings
  -- Ниже закупки плюс этот процент агент не опустится.
  add column min_margin_pct smallint not null default 5
    check (min_margin_pct between 0 and 50),
  -- Скидка от цены на ценнике, сомы в тыйынах.
  add column max_discount_minor bigint not null default 200000
    check (max_discount_minor >= 0),
  -- С этой цены агент не отвечает сам, а предлагает владельцу.
  add column ask_from_minor bigint check (ask_from_minor > 0);

-- suggested — цена агента ждёт одобрения, покупатель её не видит.
alter table public.bargain_offers drop constraint bargain_offers_status_check;
alter table public.bargain_offers add constraint bargain_offers_status_check
  check (status in ('offered', 'countered', 'accepted', 'rejected', 'suggested'));

-- -------------------------------------------------------------------------
-- Цена агента
-- -------------------------------------------------------------------------

-- Лучшая цена, которую разрешил владелец: ценник минус скидка, округлено
-- вниз до 100 сом, но не ниже минимальной цены и не ниже закупки с маржой
-- (тогда — вверх до 100 сом). Закупка неизвестна — держит только минимум.
create function private.agent_quote(
  p_org uuid,
  p_variant uuid,
  p_location uuid
)
returns bigint
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  s public.market_settings;
  v public.product_variants;
  cost bigint;
  floor_price bigint;
begin
  select * into s from public.market_settings where org_id = p_org;
  select * into v from public.product_variants where id = p_variant;
  -- Самая дешёвая по закупке единица на точке, иначе средняя закупка.
  -- Закупка бывает в долларах: переводим в валюту ценника по курсу прихода
  -- или последнему курсу. Курса нет — маржу не считаем, держит минимум.
  select min(case
           when c.currency = v.price_currency then c.cost_minor
           else round(c.cost_minor::numeric * coalesce(
             c.fx_rate_micros,
             private.latest_rate(p_org, c.currency, v.price_currency)
           ) / 1000000)::bigint
         end)
  into cost
  from public.serial_units su
  join public.serial_unit_costs c on c.id = su.id
  where su.variant_id = p_variant and su.location_id = p_location
    and su.status = 'in_stock';
  if cost is null then
    select case
             when vc.currency = v.price_currency then vc.avg_cost_minor
             else round(vc.avg_cost_minor::numeric * private.latest_rate(
               p_org, vc.currency, v.price_currency) / 1000000)::bigint
           end
    into cost
    from public.variant_costs vc where vc.id = p_variant;
  end if;
  floor_price := greatest(
    v.min_price_minor,
    coalesce(
      ceil(cost * (100 + coalesce(s.min_margin_pct, 5)) / 100.0 / 10000)::bigint
        * 10000,
      0
    )
  );
  return greatest(
    floor_price,
    (v.sale_price_minor - coalesce(s.max_discount_minor, 200000)) / 10000 * 10000
  );
end;
$$;

-- Подходящий товар магазина для модели: сначала тот, чьё название
-- начинается с модели, потом дешевле.
create function private.agent_pick(p_org uuid, p_model text)
returns table (variant_id uuid, location_id uuid)
language sql
stable
security definer
set search_path = ''
as $$
  select v.id, b.location_id
  from public.stock_balances b
  join public.product_variants v on v.id = b.variant_id
  join public.products p on p.id = v.product_id
  where b.org_id = p_org and b.qty > 0
    and v.archived_at is null and p.archived_at is null
    and private.matches_words(p.name || ' ' || coalesce(v.name, ''), p_model)
  order by lower(p.name) like lower(split_part(p_model, ' ', 1)) || '%' desc,
           v.sale_price_minor
  limit 1
$$;

-- -------------------------------------------------------------------------
-- Запрос покупателя: агенты отвечают по новым правилам
-- -------------------------------------------------------------------------

create or replace function public.torg_create_request(p jsonb)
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
  shop record;
  pick record;
  price bigint;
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

  if kind = 'buy' and model is not null then
    for shop in
      select * from public.market_settings
      where showcase_enabled and agent_enabled
    loop
      select * into pick from private.agent_pick(shop.org_id, model);
      continue when pick.variant_id is null;
      price := private.agent_quote(shop.org_id, pick.variant_id, pick.location_id);
      insert into public.bargain_offers
        (request_id, org_id, variant_id, location_id, price_minor, currency,
         perk, by_agent, status)
      select doc, shop.org_id, v.id, pick.location_id, price, v.price_currency,
             shop.gift, true,
             case when shop.ask_from_minor is not null
                       and price >= shop.ask_from_minor
                  then 'suggested' else 'offered' end
      from public.product_variants v where v.id = pick.variant_id
      on conflict (request_id, org_id) do nothing;
    end loop;
  end if;
  return doc;
end;
$$;

-- Покупатель не видит цен, которые ждут одобрения владельца.
create or replace function public.torg_my_requests()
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
          where o.request_id = r.id and o.status <> 'suggested'),
         (select case when r.kind = 'trade_in' then max(o.price_minor)
                      else min(o.price_minor) end
          from public.bargain_offers o
          where o.request_id = r.id and o.status <> 'suggested')
  from public.bargain_requests r
  where r.buyer_id = auth.uid()
  order by r.created_at desc
  limit 50
$$;

create or replace function public.torg_offers(p_request uuid)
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
    where o.request_id = p_request and o.status <> 'suggested'
    order by case when r.kind = 'trade_in' then -o.price_minor
                  else o.price_minor end;
end;
$$;

-- Запросы для магазина: + чем ответил агент и что это за товар.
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
  my_product text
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
           concat_ws(' ', p.name, nullif(v.name, ''))
    from public.bargain_requests r
    left join public.bargain_offers mine
      on mine.request_id = r.id and mine.org_id = p_org
    left join public.product_variants v on v.id = mine.variant_id
    left join public.products p on p.id = v.product_id
    where r.buyer_id is not null
      and (r.status = 'open' and r.expires_at > now()
           or mine.id is not null and r.created_at > now() - interval '7 days')
    order by r.created_at desc
    limit 100;
end;
$$;

-- p: {request_id, org_id}. «Отдать за …»: цена агента уходит покупателю.
-- Порог ставил владелец — одобряет владелец или администратор.
create function public.torg_approve_offer(p jsonb)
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
  update public.bargain_offers o
  set status = 'offered'
  from public.bargain_requests r
  where o.request_id = r.id and r.id = (p ->> 'request_id')::uuid
    and o.org_id = org and o.status = 'suggested'
    and r.status = 'open' and r.expires_at > now();
  if not found then
    raise exception 'request_closed' using errcode = 'P0001';
  end if;
end;
$$;

-- Пробный торг: что агент ответил бы на модель прямо сейчас. Ничего не
-- создаёт и покупателям не видно.
create function public.torg_agent_try(p_org uuid, p_model text)
returns table (
  product text,
  price_minor bigint,
  sale_price_minor bigint,
  perk text,
  needs_approval boolean
)
language plpgsql
stable
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  pick record;
  s public.market_settings;
  price bigint;
begin
  perform private.require_member(p_org);
  select * into pick from private.agent_pick(p_org, btrim(p_model));
  if pick.variant_id is null then
    return;
  end if;
  select * into s from public.market_settings where org_id = p_org;
  price := private.agent_quote(p_org, pick.variant_id, pick.location_id);
  return query
    select concat_ws(' ', p.name, nullif(v.name, '')), price,
           v.sale_price_minor, s.gift,
           s.ask_from_minor is not null and price >= s.ask_from_minor
    from public.product_variants v
    join public.products p on p.id = v.product_id
    where v.id = pick.variant_id;
end;
$$;

-- -------------------------------------------------------------------------
-- Настройки: новые правила
-- -------------------------------------------------------------------------

drop function public.market_get_settings(uuid);
create function public.market_get_settings(p_org uuid)
returns table (
  showcase_enabled boolean,
  agent_enabled boolean,
  max_discount_pct smallint,
  gift text,
  orders_today integer,
  sold_week integer,
  min_margin_pct smallint,
  max_discount_minor bigint,
  ask_from_minor bigint,
  showcase_items integer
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
              and o.completed_at > now() - interval '7 days'),
           coalesce(s.min_margin_pct, 5::smallint),
           coalesce(s.max_discount_minor, 200000::bigint),
           s.ask_from_minor,
           (select count(distinct b.variant_id)::integer
            from public.stock_balances b
            where b.org_id = p_org and b.qty > 0)
    from (select 1) as one
    left join public.market_settings s on s.org_id = p_org;
end;
$$;

-- p: {org_id, showcase_enabled, agent_enabled, gift?, min_margin_pct?,
--     max_discount_minor?, ask_from_minor?}
create or replace function public.market_save_settings(p jsonb)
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
    (org_id, showcase_enabled, agent_enabled, max_discount_pct, gift,
     min_margin_pct, max_discount_minor, ask_from_minor)
  values
    (org, coalesce((p ->> 'showcase_enabled')::boolean, false),
     coalesce((p ->> 'agent_enabled')::boolean, false),
     coalesce((p ->> 'max_discount_pct')::smallint, 3::smallint),
     nullif(btrim(p ->> 'gift'), ''),
     coalesce((p ->> 'min_margin_pct')::smallint, 5::smallint),
     coalesce((p ->> 'max_discount_minor')::bigint, 200000),
     (p ->> 'ask_from_minor')::bigint)
  on conflict (org_id) do update
    set showcase_enabled = excluded.showcase_enabled,
        agent_enabled = excluded.agent_enabled,
        max_discount_pct = excluded.max_discount_pct,
        gift = excluded.gift,
        min_margin_pct = excluded.min_margin_pct,
        max_discount_minor = excluded.max_discount_minor,
        ask_from_minor = excluded.ask_from_minor;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'torg_open_requests(uuid)',
    'torg_approve_offer(jsonb)',
    'torg_agent_try(uuid, text)',
    'market_get_settings(uuid)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;

revoke execute on function private.agent_quote(uuid, uuid, uuid) from public;
revoke execute on function private.agent_pick(uuid, text) from public;
