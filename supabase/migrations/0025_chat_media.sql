-- Чаты, третья часть: видео-кружки, файлы, счёт и паспорт телефона во
-- вложениях, «в сети», скрытие чатов из списка.

alter table public.chat_messages drop constraint chat_messages_kind_check;
alter table public.chat_messages add constraint chat_messages_kind_check
  check (kind in (
    'text', 'offer', 'deal', 'photo', 'voice', 'video', 'file', 'item',
    'invoice', 'passport'
  ));

-- Файл переписки — до 20 МБ: минута видео с телефона и прайс в PDF.
-- Исполняемых файлов и архивов нет намеренно: через чат ходят чужие люди.
update storage.buckets
set file_size_limit = 20971520,
    allowed_mime_types = array[
      'image/jpeg', 'image/png', 'audio/mp4', 'video/mp4', 'application/pdf',
      'text/plain', 'text/csv',
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document'
    ]
where id = 'chat-files';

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

  if v_kind not in (
    'text', 'photo', 'voice', 'video', 'file', 'item', 'invoice', 'passport'
  ) then
    raise exception 'Неверный вид сообщения' using errcode = '22023';
  end if;
  -- Файл из другого чата не приложить, в инкогнито файлов нет: они
  -- пережили бы само сообщение.
  if v_kind in ('photo', 'voice', 'video', 'file') and (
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

-- -------------------------------------------------------------------------
-- Скрыть чат из списка: вернётся с новым сообщением
-- -------------------------------------------------------------------------

alter table public.chat_members add column hidden_at timestamptz;

-- p: {chat_id, at}. Время телефона может спешить: скрываем не дальше, чем
-- до последнего сообщения, которое есть на сервере.
create function public.chat_hide(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
begin
  update public.chat_members
  set hidden_at = least((p ->> 'at')::timestamptz, now())
  where chat_id = (p ->> 'chat_id')::uuid and user_id = me;
end;
$$;

-- -------------------------------------------------------------------------
-- «В сети»
-- -------------------------------------------------------------------------

-- Отдельно от chat_members: отметка раз в минуту не должна гонять
-- синхронизацию по телефонам всех собеседников.
create table public.user_presence (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  seen_at timestamptz not null default now()
);
alter table public.user_presence enable row level security;

-- Отмечает меня и отвечает, когда были [p_users]. Видно только коллег и
-- людей из общих чатов.
create function public.chat_presence(p_users uuid[])
returns table (user_id uuid, seen_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  me uuid := private.require_user();
begin
  insert into public.user_presence (user_id, seen_at) values (me, now())
  on conflict (user_id) do update set seen_at = excluded.seen_at;
  return query
    select s.user_id, s.seen_at
    from public.user_presence s
    where s.user_id = any (p_users)
      and (
        exists (
          select 1 from public.chat_members a
          join public.chat_members b on b.chat_id = a.chat_id
          where a.user_id = me and b.user_id = s.user_id
        )
        or exists (
          select 1 from public.memberships m
          where m.user_id = s.user_id and m.is_active
            and m.org_id in (select private.user_org_ids())
        )
      );
end;
$$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'chat_hide(jsonb)',
    'chat_presence(uuid[])'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;
