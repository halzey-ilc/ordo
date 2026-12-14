-- Гость в Маркете и регистрация.
--
-- 1. Витрины, ленту, часы и историю цен видно без входа: человек сначала
--    смотрит, а аккаунт заводит, когда бронирует, торгуется или пишет.
--    Отдаём только магазины с включённой витриной и ровно те же столбцы,
--    что и раньше: закупочных цен и людей в ответах нет. Всё личное
--    (брони, чаты, Торг, телефон магазина) по-прежнему требует входа.
-- 2. Имя из Google и Telegram попадает в профиль.
-- 3. Подтверждённый позже номер попадает в профиль: по нему приглашают.
-- 4. Свободные ники — для подсказок.

create or replace function public.market_search(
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
  warranty_months smallint,
  photo_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select v.id, o.id, o.name, l.id, l.name, l.address, p.name, v.name, p.brand,
         p.tracking = 'serial', v.sale_price_minor, v.price_currency, b.qty,
         v.warranty_months, p.photo_path
  from public.stock_balances b
  join public.product_variants v on v.id = b.variant_id
  join public.products p on p.id = v.product_id
  join public.locations l on l.id = b.location_id
  join public.organizations o on o.id = b.org_id
  join public.market_settings s on s.org_id = o.id and s.showcase_enabled
  where b.qty > 0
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

create or replace function public.market_price_history(p_variants uuid[])
returns table (variant_id uuid, price_minor bigint, currency text, created_at timestamptz)
language sql
stable
security definer
set search_path = ''
as $$
  select h.variant_id, h.price_minor, h.currency, h.created_at
  from public.variant_price_log h
  join public.market_settings s on s.org_id = h.org_id and s.showcase_enabled
  where h.variant_id = any (p_variants[1:200])
    and h.created_at > now() - interval '90 days'
  order by h.created_at
  limit 2000
$$;

create or replace function public.market_feed()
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
  order by e.at desc
  limit 20
$$;

create or replace function public.market_hours()
returns table (org_id uuid, opens_at text, closes_at text)
language sql
stable
security definer
set search_path = ''
as $$
  select s.org_id, to_char(s.opens_at, 'HH24:MI'), to_char(s.closes_at, 'HH24:MI')
  from public.market_settings s
  where s.opens_at is not null
    and (s.showcase_enabled or s.org_id in (select private.manager_org_ids()))
$$;

grant execute on function public.market_search(text, uuid, integer) to anon;
grant execute on function public.market_price_history(uuid[]) to anon;
grant execute on function public.market_feed() to anon;
grant execute on function public.market_hours() to anon;

-- -------------------------------------------------------------------------
-- Профиль из Google и Telegram
-- -------------------------------------------------------------------------

create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, phone, full_name)
  values (
    new.id,
    -- Вход не по номеру: пустая строка — это «нет номера».
    nullif(new.phone, ''),
    left(nullif(btrim(coalesce(
      new.raw_user_meta_data ->> 'full_name',
      new.raw_user_meta_data ->> 'name'
    )), ''), 60)
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Номер меняет только сам вход, после кода: вписать чужой в профиль нельзя.
create function private.sync_profile_phone()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.profiles set phone = nullif(new.phone, '') where id = new.id;
  return new;
end;
$$;

create trigger on_auth_user_phone_changed
  after update of phone on auth.users
  for each row when (new.phone is distinct from old.phone)
  execute function private.sync_profile_phone();

-- -------------------------------------------------------------------------
-- Ники
-- -------------------------------------------------------------------------

create function private.reserved_nicknames()
returns text[]
language sql
immutable
set search_path = ''
as $$
  select array['ordo', 'admin', 'support', 'market', 'torg', 'help',
               'ordo_market', 'ordomarket', 'ordo_support', 'ordo_torg']
$$;

-- Какие из предложенных ников свободны. Порядок сохраняется: первым идёт
-- самый похожий на имя. Не больше двенадцати за раз: это подсказка, а не
-- способ выкачать список людей.
create function public.nicknames_free(p_nicknames text[])
returns setof text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
begin
  return query
    select c.nick
    from unnest(p_nicknames[1:12]) with ordinality as c(nick, n)
    where c.nick ~ '^[a-z][a-z0-9_]{3,23}$'
      and c.nick <> all (private.reserved_nicknames())
      and not exists (
        select 1 from public.profiles p
        where p.nickname = c.nick and p.id <> me
      )
    order by c.n;
end;
$$;

revoke execute on function private.sync_profile_phone() from public, anon, authenticated;
revoke execute on function private.reserved_nicknames() from public, anon, authenticated;
revoke execute on function public.nicknames_free(text[]) from public, anon;
grant execute on function public.nicknames_free(text[]) to authenticated;

-- Один список занятых слов на обе функции.
create or replace function public.set_my_nickname(p_nickname text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_nick text := nullif(lower(btrim(p_nickname, ' @')), '');
begin
  if v_nick is not null and v_nick !~ '^[a-z][a-z0-9_]{3,23}$' then
    raise exception 'nickname_invalid' using errcode = '22023';
  end if;
  if v_nick = any (private.reserved_nicknames()) then
    raise exception 'nickname_taken' using errcode = '23505';
  end if;
  begin
    update public.profiles set nickname = v_nick where id = me;
  exception when unique_violation then
    raise exception 'nickname_taken' using errcode = '23505';
  end;
  update public.chat_members m set nickname = v_nick
  from public.profiles p
  where m.user_id = me and p.id = me
    and (not m.is_buyer or p.show_to_shops);
  return v_nick;
end;
$$;
