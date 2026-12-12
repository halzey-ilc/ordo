-- Чаты, вторая часть: фото, голос и карточка товара в переписке, ответ на
-- сообщение, инкогнито-чат с таймером и рассылка покупателям.
--
-- Инкогнито — это обещание «сообщения исчезнут», а не шифрование: сервер
-- удаляет строку по истечении срока, PowerSync убирает её с телефонов.

alter table public.chats
  -- Срок жизни сообщений. null — обычный чат.
  add column ttl_seconds integer
    check (ttl_seconds is null or ttl_seconds between 60 and 604800);

alter table public.chat_messages drop constraint chat_messages_kind_check;
alter table public.chat_messages
  add constraint chat_messages_kind_check
    check (kind in ('text', 'offer', 'deal', 'photo', 'voice', 'item')),
  add column reply_to uuid references public.chat_messages (id) on delete set null,
  -- Снимок для карточки: у фото и голоса путь файла, у товара название и
  -- цена. Каталог магазина покупателю на устройство не идёт.
  add column meta jsonb,
  add column expires_at timestamptz;
create index chat_messages_expires on public.chat_messages (expires_at)
  where expires_at is not null;
create index chat_messages_reply on public.chat_messages (reply_to)
  where reply_to is not null;

-- -------------------------------------------------------------------------
-- Файлы переписки: закрытый бакет, путь <chat_id>/<папка>/<uuid>.<ext>
-- -------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('chat-files', 'chat-files', false, 5242880, array['image/jpeg', 'audio/mp4'])
on conflict (id) do nothing;

create policy chat_files_select on storage.objects for select
  to authenticated using (
    bucket_id = 'chat-files'
    and private.photo_org(name) in (select private.user_chat_ids())
  );
create policy chat_files_insert on storage.objects for insert
  to authenticated with check (
    bucket_id = 'chat-files'
    and private.photo_org(name) in (select private.user_chat_ids())
  );

-- -------------------------------------------------------------------------
-- Создание чата: + ttl_seconds
-- -------------------------------------------------------------------------

-- p: {id, kind: direct|group, title?, member_ids: [uuid], ttl_seconds?}.
-- Инкогнито бывает только личным и живёт рядом с обычным чатом.
create or replace function public.chat_create(p jsonb)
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
  v_ttl integer := (p ->> 'ttl_seconds')::integer;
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
  if v_kind = 'group' and v_ttl is not null then
    raise exception 'Инкогнито бывает только личным' using errcode = '22023';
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
      and (c.ttl_seconds is null) = (v_ttl is null)
      and exists (select 1 from public.chat_members a where a.chat_id = c.id and a.user_id = me)
      and exists (select 1 from public.chat_members b where b.chat_id = c.id and b.user_id = v_members[1])
    limit 1;
    if v_existing is not null then
      -- Новый срок действует на следующие сообщения.
      if v_ttl is not null then
        update public.chats set ttl_seconds = v_ttl where id = v_existing;
      end if;
      return v_existing;
    end if;
  end if;

  -- Повтор того же запроса (обрыв связи после записи) возвращает тот же чат.
  if exists (select 1 from public.chats where id = v_id) then
    return v_id;
  end if;

  insert into public.chats (id, kind, title, created_by, ttl_seconds)
  values (v_id, v_kind, case when v_kind = 'group' then v_title end, me, v_ttl);
  perform private.add_chat_member(v_id, me);
  perform private.add_chat_member(v_id, u) from unnest(v_members) as u;
  return v_id;
end;
$$;

-- -------------------------------------------------------------------------
-- Сообщение: + вид, ответ, снимок карточки, срок жизни
-- -------------------------------------------------------------------------

create function private.purge_expired_messages()
returns void
language sql
security definer
set search_path = ''
as $$
  delete from public.chat_messages where expires_at < now()
$$;

-- p: {id, chat_id, body, kind?, reply_to?, meta?}. Повтор с тем же id
-- ничего не меняет.
create or replace function public.post_chat_message(p jsonb)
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
  v_kind text := coalesce(p ->> 'kind', 'text');
  v_reply uuid := (p ->> 'reply_to')::uuid;
  v_meta jsonb := p -> 'meta';
  c public.chats;
begin
  if not exists (
    select 1 from public.chat_members where chat_id = v_chat and user_id = me
  ) then
    raise exception 'Нет доступа к чату' using errcode = '42501';
  end if;
  select * into c from public.chats where id = v_chat;

  if v_kind not in ('text', 'photo', 'voice', 'item') then
    raise exception 'Неверный вид сообщения' using errcode = '22023';
  end if;
  -- Файл из другого чата не приложить, в инкогнито файлов нет: они
  -- пережили бы само сообщение.
  if v_kind in ('photo', 'voice') and (
    c.ttl_seconds is not null
    or coalesce(v_meta ->> 'path', '') not like v_chat::text || '/%'
  ) then
    raise exception 'Неверный файл' using errcode = '22023';
  end if;
  if length(v_meta::text) > 2000 then
    raise exception 'Слишком большая карточка' using errcode = '22023';
  end if;
  -- Ответ на исчезнувшее или чужое сообщение — просто сообщение.
  if not exists (
    select 1 from public.chat_messages where id = v_reply and chat_id = v_chat
  ) then
    v_reply := null;
  end if;

  insert into public.chat_messages
    (id, chat_id, sender_id, body, kind, reply_to, meta, expires_at)
  values
    (v_id, v_chat, me, v_body, v_kind, v_reply,
     case when jsonb_typeof(v_meta) = 'object' then v_meta end,
     now() + make_interval(secs => c.ttl_seconds))
  on conflict (id) do nothing;
  if not found then
    return v_id;
  end if;

  update public.chats
  set last_message_at = now(),
      -- Текст инкогнито не должен пережить само сообщение.
      last_message = case when c.ttl_seconds is null then left(v_body, 200) end,
      last_sender_id = me
  where id = v_chat;

  -- Сообщение — это и прочитанный до него чат у автора.
  update public.chat_members set last_read_at = now()
  where chat_id = v_chat and user_id = me;

  if c.kind = 'customer' then
    perform private.sync_shop_members(c.id, c.org_id);
  end if;
  perform private.purge_expired_messages();
  return v_id;
end;
$$;

create or replace function public.chat_mark_read(p jsonb)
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
  perform private.purge_expired_messages();
end;
$$;

-- -------------------------------------------------------------------------
-- Рассылка покупателям
-- -------------------------------------------------------------------------

create table public.chat_broadcasts (
  id uuid primary key,
  org_id uuid not null references public.organizations (id),
  body text not null check (length(btrim(body)) between 1 and 1000),
  recipients integer not null default 0,
  created_by uuid not null references public.profiles (id),
  created_at timestamptz not null default now()
);
alter table public.chat_broadcasts enable row level security;
create index chat_broadcasts_org on public.chat_broadcasts (org_id, created_at desc);
create policy chat_broadcasts_select on public.chat_broadcasts for select
  to authenticated using (org_id in (select private.manager_org_ids()));

-- Кому уйдёт рассылка: кто уже писал магазину или забирал бронь.
create function private.broadcast_buyers(p_org uuid)
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select buyer_id from public.chats
  where org_id = p_org and kind = 'customer'
  union
  select buyer_id from public.online_orders
  where org_id = p_org and status = 'completed' and buyer_id is not null
$$;

create function public.chat_broadcast_count(p_org uuid)
returns integer
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_org not in (select private.manager_org_ids()) then
    raise exception 'Только владелец или администратор' using errcode = '42501';
  end if;
  return (select count(*)::integer from private.broadcast_buyers(p_org));
end;
$$;

-- p: {id, org_id, body}. Возвращает число получателей. Повтор с тем же id
-- не шлёт второй раз. Не чаще раза в сутки: чат — не канал для спама.
create function public.chat_broadcast(p jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_id uuid := (p ->> 'id')::uuid;
  v_org uuid := (p ->> 'org_id')::uuid;
  v_body text := btrim(p ->> 'body');
  v_buyer uuid;
  v_chat uuid;
  v_count integer := 0;
begin
  if v_org is null or v_org not in (select private.manager_org_ids()) then
    raise exception 'Только владелец или администратор' using errcode = '42501';
  end if;
  -- Две одновременные рассылки одного магазина идут по очереди.
  perform pg_advisory_xact_lock(hashtextextended(v_org::text, 23));
  select recipients into v_count from public.chat_broadcasts where id = v_id;
  if found then
    return v_count;
  end if;
  if exists (
    select 1 from public.chat_broadcasts
    where org_id = v_org and created_at > now() - interval '1 day'
  ) then
    raise exception 'broadcast_too_often' using errcode = 'P0001';
  end if;

  insert into public.chat_broadcasts (id, org_id, body, created_by)
  values (v_id, v_org, v_body, me);
  v_count := 0;
  for v_buyer in select * from private.broadcast_buyers(v_org) loop
    insert into public.chats (kind, title, org_id, buyer_id, created_by)
    select 'customer', o.name, v_org, v_buyer, me
    from public.organizations o where o.id = v_org
    on conflict (org_id, buyer_id) where kind = 'customer'
      do update set title = excluded.title
    returning id into v_chat;
    perform private.add_chat_member(v_chat, v_buyer, true);
    perform private.sync_shop_members(v_chat, v_org);
    insert into public.chat_messages (id, chat_id, sender_id, body)
    values (gen_random_uuid(), v_chat, me, v_body);
    update public.chats
    set last_message_at = now(), last_message = left(v_body, 200),
        last_sender_id = me
    where id = v_chat;
    v_count := v_count + 1;
  end loop;
  update public.chat_broadcasts set recipients = v_count where id = v_id;
  return v_count;
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'chat_broadcast_count(uuid)',
    'chat_broadcast(jsonb)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;

revoke execute on function private.purge_expired_messages() from public;
revoke execute on function private.broadcast_buyers(uuid) from public;
