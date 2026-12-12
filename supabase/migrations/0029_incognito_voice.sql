-- Голосовые в инкогнито и имя сотрудника для покупателя.

-- -------------------------------------------------------------------------
-- Файл инкогнито живёт, пока живо сообщение
-- -------------------------------------------------------------------------

-- Обычный чат: файл виден участникам. Инкогнито: только пока есть живое
-- сообщение с этим файлом. Час после отправки файл видит и сам отправитель:
-- он загружается раньше, чем приходит сообщение.
create function private.chat_file_open(p_name text, p_owner text, p_at timestamptz)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select c.ttl_seconds is null
      or exists (
        select 1 from public.chat_messages m
        where m.chat_id = c.id and m.meta ->> 'path' = p_name
          and m.expires_at > now()
      )
      or (p_owner = auth.uid()::text and p_at > now() - interval '1 hour')
    from public.chats c
    where c.id = private.photo_org(p_name)
  ), false)
$$;
grant execute on function private.chat_file_open(text, text, timestamptz)
  to authenticated;

drop policy chat_files_select on storage.objects;
create policy chat_files_select on storage.objects for select
  to authenticated using (
    bucket_id = 'chat-files'
    and private.photo_org(name) in (select private.user_chat_ids())
    and private.chat_file_open(name, owner_id, created_at)
  );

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
  -- Файл из другого чата не приложить. В инкогнито можно только голос: его
  -- файл закрывается вместе с сообщением (chat_file_open).
  if v_kind in ('photo', 'voice', 'video', 'file') and (
    (c.ttl_seconds is not null and v_kind <> 'voice')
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
-- Кто отвечает покупателю
-- -------------------------------------------------------------------------

-- Имя вписывает владелец вместе с номером: имена сотрудников из профилей
-- покупателям сами не показываем.
alter table public.market_settings
  add column contact_name text
    check (contact_name is null or length(contact_name) between 1 and 60);

-- Состав столбцов меняется, поэтому функция создаётся заново.
drop function public.market_shop_contact(uuid);
create function public.market_shop_contact(p_org uuid)
returns table (phone text, reply_minutes integer, name text, online boolean)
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
            and b.created_at > now() - interval '30 days' and r.at is not null),
         s.contact_name,
         -- «На связи»: кто-то из магазина был в приложении только что.
         exists (
           select 1 from public.memberships m
           join public.user_presence u on u.user_id = m.user_id
           where m.org_id = p_org and m.is_active
             and u.seen_at > now() - interval '3 minutes'
         )
  from public.market_settings s
  where s.org_id = p_org and s.showcase_enabled and auth.uid() is not null
$$;

create or replace function public.market_set_contact(p jsonb)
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
  insert into public.market_settings (org_id, contact_phone, contact_name)
  values (
    org,
    nullif(regexp_replace(p ->> 'phone', '[^0-9+]', '', 'g'), ''),
    nullif(btrim(p ->> 'name'), '')
  )
  on conflict (org_id) do update set
    contact_phone = excluded.contact_phone,
    -- Старое приложение имени не знает и стереть его не должно.
    contact_name = case when p ? 'name' then excluded.contact_name
                        else market_settings.contact_name end;
end;
$$;

revoke execute on function public.market_shop_contact(uuid) from public, anon;
grant execute on function public.market_shop_contact(uuid) to authenticated;
