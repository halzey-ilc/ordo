-- Чаты (F-20..24): личные и групповые чаты команды и чат покупателя
-- с магазином из Ordo Market.
--
-- Доступ только через участие: строка в chat_members. Покупатель видит
-- лишь свой чат с магазином, сотрудники магазина — все чаты покупателей
-- своего магазина (участниками их делает сервер).
--
-- Сообщения и отметка «прочитано» приходят документами через очередь
-- PowerSync (post_chat_message, chat_mark_read): без сети они ждут в
-- очереди, повтор после обрыва не создаёт дубль. Создание чата — онлайн.

-- -------------------------------------------------------------------------
-- Таблицы
-- -------------------------------------------------------------------------

create table public.chats (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('direct', 'group', 'customer')),
  -- Название группы. В чате покупателя — название магазина.
  title text check (title is null or length(btrim(title)) between 1 and 80),
  -- Магазин чата покупателя. У чатов команды — null.
  org_id uuid references public.organizations (id),
  buyer_id uuid references auth.users (id),
  -- Последняя бронь покупателя в этом магазине: показываем над перепиской.
  order_id uuid references public.online_orders (id),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  -- Превью для списка, чтобы не тянуть последнее сообщение запросом.
  last_message_at timestamptz,
  last_message text,
  last_sender_id uuid,
  check ((kind = 'customer') = (buyer_id is not null and org_id is not null))
);
alter table public.chats enable row level security;
-- Один чат покупателя с магазином: повторное «Написать» открывает его же.
create unique index chats_customer_unique on public.chats (org_id, buyer_id)
  where kind = 'customer';

create table public.chat_members (
  id uuid primary key default gen_random_uuid(),
  chat_id uuid not null references public.chats (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  -- Имя на момент входа в чат: профили других людей на устройство не идут.
  display_name text,
  -- Покупатель в чате с магазином: его подписи и номер магазину не видны.
  is_buyer boolean not null default false,
  last_read_at timestamptz,
  created_at timestamptz not null default now(),
  unique (chat_id, user_id)
);
alter table public.chat_members enable row level security;
create index chat_members_user on public.chat_members (user_id);

create table public.chat_messages (
  id uuid primary key,
  chat_id uuid not null references public.chats (id) on delete cascade,
  sender_id uuid not null references auth.users (id),
  body text not null check (length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);
alter table public.chat_messages enable row level security;
create index chat_messages_chat on public.chat_messages (chat_id, created_at);

-- -------------------------------------------------------------------------
-- Права: только чтение, запись через функции ниже
-- -------------------------------------------------------------------------

create function private.user_chat_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select chat_id from public.chat_members where user_id = auth.uid()
$$;

create policy chats_select on public.chats for select to authenticated
  using (id in (select private.user_chat_ids()));
create policy chat_members_select on public.chat_members for select to authenticated
  using (chat_id in (select private.user_chat_ids()));
create policy chat_messages_select on public.chat_messages for select to authenticated
  using (chat_id in (select private.user_chat_ids()));

-- -------------------------------------------------------------------------
-- Участники
-- -------------------------------------------------------------------------

create function private.add_chat_member(
  p_chat uuid,
  p_user uuid,
  p_buyer boolean default false
)
returns void
language sql
security definer
set search_path = ''
as $$
  insert into public.chat_members (chat_id, user_id, display_name, is_buyer)
  select p_chat, p_user,
         -- Имя покупателя магазину не показываем, только «Покупатель».
         case when p_buyer then null else nullif(btrim(p.full_name), '') end,
         p_buyer
  from public.profiles p
  where p.id = p_user
  on conflict (chat_id, user_id) do nothing
$$;

-- Все активные сотрудники магазина — участники чата покупателя. Вызывается
-- при создании и на каждом сообщении: новый продавец увидит чат со
-- следующего сообщения.
create function private.sync_shop_members(p_chat uuid, p_org uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  select private.add_chat_member(p_chat, m.user_id)
  from public.memberships m
  where m.org_id = p_org and m.is_active
$$;

-- -------------------------------------------------------------------------
-- Создание чатов
-- -------------------------------------------------------------------------

-- С кем можно начать чат: активные коллеги по организациям. Продавцы
-- других магазинов — позже, вместе с группами этажа (F-22).
create function public.chat_contacts()
returns table (user_id uuid, full_name text, role text, org_name text)
language sql
stable
security definer
set search_path = ''
as $$
  select distinct on (m.user_id)
         m.user_id, p.full_name, m.role, o.name
  from public.memberships m
  join public.profiles p on p.id = m.user_id
  join public.organizations o on o.id = m.org_id
  where m.is_active
    and m.org_id in (select private.user_org_ids())
    and m.user_id <> auth.uid()
  order by m.user_id, m.role
$$;

-- p: {id, kind: direct|group, title?, member_ids: [uuid]}. Личный чат с тем
-- же человеком не дублируется: вернётся существующий.
create function public.chat_create(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_kind text := p ->> 'kind';
  v_id uuid := coalesce((p ->> 'id')::uuid, gen_random_uuid());
  v_title text := nullif(btrim(p ->> 'title'), '');
  v_members uuid[];
  v_existing uuid;
begin
  select coalesce(array_agg(distinct x::uuid), '{}')
  into v_members
  from jsonb_array_elements_text(coalesce(p -> 'member_ids', '[]')) as x
  where x::uuid <> me;

  if v_kind not in ('direct', 'group') then
    raise exception 'Неверный вид чата' using errcode = '22023';
  end if;
  if cardinality(v_members) = 0
     or (v_kind = 'direct' and cardinality(v_members) <> 1) then
    raise exception 'Неверный состав чата' using errcode = '22023';
  end if;
  if v_kind = 'group' and v_title is null then
    raise exception 'У группы нужно название' using errcode = '22023';
  end if;
  -- Только коллеги: посторонние люди в чат команды не попадают.
  if exists (
    select 1 from unnest(v_members) as u
    where u not in (
      select m.user_id from public.memberships m
      where m.is_active and m.org_id in (select private.user_org_ids())
    )
  ) then
    raise exception 'Можно добавить только коллег' using errcode = '42501';
  end if;

  if v_kind = 'direct' then
    select c.id into v_existing
    from public.chats c
    where c.kind = 'direct'
      and exists (select 1 from public.chat_members a where a.chat_id = c.id and a.user_id = me)
      and exists (select 1 from public.chat_members b where b.chat_id = c.id and b.user_id = v_members[1])
    limit 1;
    if v_existing is not null then
      return v_existing;
    end if;
  end if;

  -- Повтор того же запроса (обрыв связи после записи) возвращает тот же чат.
  if exists (select 1 from public.chats where id = v_id) then
    return v_id;
  end if;

  insert into public.chats (id, kind, title, created_by)
  values (v_id, v_kind, case when v_kind = 'group' then v_title end, me);
  perform private.add_chat_member(v_id, me);
  perform private.add_chat_member(v_id, u) from unnest(v_members) as u;
  return v_id;
end;
$$;

-- Покупатель пишет магазину. p: {org_id, order_id?}. Возвращает чат.
create function public.chat_open_shop(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_org uuid := (p ->> 'org_id')::uuid;
  v_order uuid := (p ->> 'order_id')::uuid;
  v_id uuid;
begin
  if v_org is null or not exists (select 1 from public.organizations where id = v_org) then
    raise exception 'Нет такого магазина' using errcode = '22023';
  end if;
  -- Бронь только своя и только в этом магазине.
  if v_order is not null and not exists (
    select 1 from public.online_orders
    where id = v_order and buyer_id = me and org_id = v_org
  ) then
    raise exception 'Нет такой брони' using errcode = '42501';
  end if;

  insert into public.chats (kind, title, org_id, buyer_id, order_id, created_by)
  select 'customer', o.name, v_org, me, v_order, me
  from public.organizations o where o.id = v_org
  on conflict (org_id, buyer_id) where kind = 'customer'
    do update set order_id = coalesce(excluded.order_id, public.chats.order_id)
  returning id into v_id;

  perform private.add_chat_member(v_id, me, true);
  perform private.sync_shop_members(v_id, v_org);
  return v_id;
end;
$$;

-- -------------------------------------------------------------------------
-- Документы из очереди PowerSync
-- -------------------------------------------------------------------------

-- p: {id, chat_id, body}. Повтор с тем же id ничего не меняет.
create function public.post_chat_message(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_id uuid := (p ->> 'id')::uuid;
  v_chat uuid := (p ->> 'chat_id')::uuid;
  v_body text := btrim(p ->> 'body');
  c public.chats;
begin
  if not exists (
    select 1 from public.chat_members where chat_id = v_chat and user_id = me
  ) then
    raise exception 'Нет доступа к чату' using errcode = '42501';
  end if;

  insert into public.chat_messages (id, chat_id, sender_id, body)
  values (v_id, v_chat, me, v_body)
  on conflict (id) do nothing;
  if not found then
    return v_id;
  end if;

  update public.chats
  set last_message_at = now(),
      last_message = left(v_body, 200),
      last_sender_id = me
  where id = v_chat
  returning * into c;

  -- Сообщение — это и прочитанный до него чат у автора.
  update public.chat_members set last_read_at = now()
  where chat_id = v_chat and user_id = me;

  if c.kind = 'customer' then
    perform private.sync_shop_members(c.id, c.org_id);
  end if;
  return v_id;
end;
$$;

-- p: {chat_id, read_at}. Отметка только растёт: старый документ из
-- очереди не вернёт непрочитанное.
create function public.chat_mark_read(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
begin
  update public.chat_members
  set last_read_at = greatest(
    coalesce(last_read_at, '-infinity'),
    least((p ->> 'read_at')::timestamptz, now())
  )
  where chat_id = (p ->> 'chat_id')::uuid and user_id = me;
end;
$$;

-- -------------------------------------------------------------------------
-- Брони покупателя: магазин нужен, чтобы написать ему из «Мои»
-- -------------------------------------------------------------------------

drop function public.market_my_orders();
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
  imei text,
  org_id uuid
)
language sql
stable
security definer
set search_path = ''
as $$
  select o.id, o.status, o.code, o.total_minor, o.currency, o.created_at,
         o.completed_at, org.name, l.name, l.address, p.name, v.name,
         v.warranty_months, su.imei1, o.org_id
  from public.online_orders o
  join public.organizations org on org.id = o.org_id
  join public.product_variants v on v.id = o.variant_id
  join public.products p on p.id = v.product_id
  left join public.locations l on l.id = o.location_id
  left join public.serial_units su on su.id = o.serial_unit_id
  where o.buyer_id = auth.uid()
  order by o.created_at desc
$$;

-- -------------------------------------------------------------------------
-- Права на функции и публикация
-- -------------------------------------------------------------------------

do $$
declare
  f text;
begin
  foreach f in array array[
    'market_my_orders()',
    'chat_contacts()',
    'chat_create(jsonb)',
    'chat_open_shop(jsonb)',
    'post_chat_message(jsonb)',
    'chat_mark_read(jsonb)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;

revoke execute on function private.add_chat_member(uuid, uuid, boolean) from public;
revoke execute on function private.sync_shop_members(uuid, uuid) from public;

alter publication powersync add table
  public.chats,
  public.chat_members,
  public.chat_messages;
