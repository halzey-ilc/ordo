-- Ники и удобство больших групп (ADR 0016): поиск по нику, администраторы,
-- вход по коду, закреплённое сообщение, отметки на сообщениях, правка и
-- удаление своего, личные настройки чата.

-- -------------------------------------------------------------------------
-- Ник
-- -------------------------------------------------------------------------

-- Хранится строчными: «Azamat» и «azamat» — один человек.
alter table public.profiles add column nickname text
  check (nickname ~ '^[a-z][a-z0-9_]{3,23}$');
create unique index profiles_nickname_unique
  on public.profiles (nickname text_pattern_ops);

-- Снимок ника у участника, как имя и фото: чужие профили на телефон не идут.
alter table public.chat_members
  add column nickname text,
  add column is_admin boolean not null default false;

create or replace function private.fill_chat_member()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  person public.profiles;
begin
  select * into person from public.profiles where id = new.user_id;
  if new.is_buyer and not coalesce(person.show_to_shops, false) then
    new.display_name := null;
    new.avatar_path := null;
    new.nickname := null;
  else
    new.display_name := coalesce(new.display_name, nullif(btrim(person.full_name), ''));
    new.avatar_path := person.avatar_path;
    new.nickname := person.nickname;
  end if;
  return new;
end;
$$;

-- Ник меняется онлайн: занят он или нет, знает только сервер. Пустая строка
-- убирает ник, и по нему больше не найти.
create function public.set_my_nickname(p_nickname text)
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
  if v_nick in ('ordo', 'admin', 'support', 'market', 'torg', 'help') then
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

create or replace function public.update_my_profile(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_name text := nullif(btrim(p ->> 'full_name'), '');
  person public.profiles;
begin
  if length(v_name) > 60 then
    raise exception 'Имя слишком длинное' using errcode = '22023';
  end if;
  update public.profiles
  set full_name = coalesce(v_name, full_name),
      avatar_path = case when p ? 'avatar_path'
        then nullif(p ->> 'avatar_path', '') else avatar_path end,
      show_to_shops = coalesce((p ->> 'show_to_shops')::boolean, show_to_shops),
      findable_by_phone = coalesce(
        (p ->> 'findable_by_phone')::boolean, findable_by_phone),
      account_kind = coalesce(p ->> 'account_kind', account_kind)
  where id = me
  returning * into person;

  update public.chat_members m
  set avatar_path = case when m.is_buyer and not person.show_to_shops
        then null else person.avatar_path end,
      nickname = case when m.is_buyer and not person.show_to_shops
        then null else person.nickname end,
      display_name = case
        when m.is_buyer and not person.show_to_shops then null
        -- В группе этажа имя стоит вместе с магазином.
        when c.kind = 'floor' then private.floor_display_name(me)
        else nullif(btrim(person.full_name), '')
      end
  from public.chats c
  where c.id = m.chat_id and m.user_id = me;
end;
$$;

-- -------------------------------------------------------------------------
-- Поиск по нику
-- -------------------------------------------------------------------------

-- Поиск по нику и попытки войти по коду считаем отдельно от номеров.
alter table private.phone_lookups
  add column kind text not null default 'phone'
    check (kind in ('phone', 'nick', 'code'));

create or replace function public.chat_find_person(p_phone text)
returns table (user_id uuid, full_name text, avatar_path text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_digits text := regexp_replace(coalesce(p_phone, ''), '\D', '', 'g');
  v_found uuid;
begin
  if v_digits !~ '^996[0-9]{9}$' then
    raise exception 'Нужен полный номер' using errcode = '22023';
  end if;
  -- Одновременные запросы одного человека не обходят счётчик.
  perform pg_advisory_xact_lock(hashtextextended('phone_lookup' || me::text, 0));
  if (select count(*) from private.phone_lookups l
      where l.user_id = me and l.kind = 'phone'
        and l.created_at > now() - interval '1 hour') >= 20
  then
    raise exception 'lookup_too_often' using errcode = '22023';
  end if;

  select p.id into v_found
  from public.profiles p
  where regexp_replace(p.phone, '\D', '', 'g') = v_digits
    and p.findable_by_phone and p.id <> me
  limit 1;
  insert into private.phone_lookups (user_id, found_id) values (me, v_found);

  return query
    select p.id, p.full_name, p.avatar_path
    from public.profiles p where p.id = v_found;
end;
$$;

-- Ник человек придумал сам, чтобы его находили, поэтому ищем и по началу.
-- Меньше четырёх букв — слишком похоже на перебор всех подряд.
create function public.chat_find_by_nickname(p_query text)
returns table (user_id uuid, full_name text, avatar_path text, nickname text)
language plpgsql
security definer
set search_path = ''
as $$
#variable_conflict use_column
declare
  me uuid := private.require_user();
  v_nick text := lower(btrim(coalesce(p_query, ''), ' @'));
  v_found uuid[];
begin
  if v_nick !~ '^[a-z][a-z0-9_]{3,23}$' then
    raise exception 'nickname_invalid' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('phone_lookup' || me::text, 0));
  -- Один поиск — одно время транзакции, сколько бы людей ни нашлось.
  if (select count(distinct l.created_at) from private.phone_lookups l
      where l.user_id = me and l.kind = 'nick'
        and l.created_at > now() - interval '1 hour') >= 60
  then
    raise exception 'lookup_too_often' using errcode = '22023';
  end if;

  select array_agg(f.id) into v_found from (
    select p.id from public.profiles p
    -- «_» в нике — буква, а не шаблон.
    where p.nickname like replace(v_nick, '_', '\_') || '%' and p.id <> me
    order by p.nickname = v_nick desc, p.nickname
    limit 5
  ) f;
  insert into private.phone_lookups (user_id, kind) values (me, 'nick');
  insert into private.phone_lookups (user_id, found_id, kind)
  select me, u, 'nick' from unnest(v_found) as u;

  return query
    select p.id, p.full_name, p.avatar_path, p.nickname
    from public.profiles p where p.id = any (v_found)
    order by p.nickname = v_nick desc, p.nickname;
end;
$$;

-- Написать можно и соседу по группе: продавцы этажа договариваются лично.
-- В список «Люди» они не попадают: там только свои и найденные.
create function private.reachable_user_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select private.known_user_ids()
  union
  select other.user_id
  from public.chat_members mine
  join public.chats c on c.id = mine.chat_id and c.kind in ('group', 'floor')
  join public.chat_members other on other.chat_id = c.id
  where mine.user_id = auth.uid() and other.user_id <> auth.uid()
$$;
revoke execute on function private.reachable_user_ids() from public;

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
  if exists (
    select 1 from unnest(v_members) as u
    where u not in (select private.reachable_user_ids())
  ) then
    raise exception 'Можно добавить только знакомых' using errcode = '42501';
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
-- Группы: администраторы, «пишут только администраторы», вход по коду
-- -------------------------------------------------------------------------

alter table public.chats
  add column admins_only boolean not null default false,
  add column pinned_message_id uuid
    references public.chat_messages (id) on delete set null;

-- Создатель — администратор всегда, остальных назначает он.
create function private.is_chat_admin(p_chat uuid, p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.chats c
    join public.chat_members m on m.chat_id = c.id and m.user_id = p_user
    where c.id = p_chat and (c.created_by = p_user or m.is_admin)
  )
$$;
revoke execute on function private.is_chat_admin(uuid, uuid) from public;

create function private.require_chat_admin(p_chat uuid)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not private.is_chat_admin(p_chat, auth.uid()) then
    raise exception 'Это может администратор группы' using errcode = '42501';
  end if;
end;
$$;
revoke execute on function private.require_chat_admin(uuid) from public;

-- p: {chat_id, title?, photo_path?, admins_only?}. Раньше менял любой
-- участник; в группе на двести человек так нельзя.
create or replace function public.chat_group_update(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
  v_photo text := nullif(p ->> 'photo_path', '');
begin
  perform private.require_chat_admin(c.id);
  -- Фото — только из своей папки: чужой файл группе не подставить.
  if v_photo is not null and split_part(v_photo, '/', 1) <> auth.uid()::text then
    raise exception 'Чужое фото' using errcode = '42501';
  end if;
  update public.chats
  set title = coalesce(nullif(btrim(p ->> 'title'), ''), title),
      photo_path = case when p ? 'photo_path' then v_photo else photo_path end,
      admins_only = coalesce((p ->> 'admins_only')::boolean, admins_only)
  where id = c.id;
end;
$$;

-- p: {chat_id, user_id, admin}. Назначает только создатель.
create function public.chat_group_admin(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
begin
  if c.created_by is distinct from auth.uid() then
    raise exception 'Администраторов назначает создатель' using errcode = '42501';
  end if;
  update public.chat_members
  set is_admin = coalesce((p ->> 'admin')::boolean, false)
  where chat_id = c.id and user_id = (p ->> 'user_id')::uuid;
end;
$$;

-- p: {chat_id, user_id?}. Без user_id — выйти самому. Администратор убирает
-- участников, но не создателя и не другого администратора.
create or replace function public.chat_group_remove(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
  v_user uuid := coalesce((p ->> 'user_id')::uuid, me);
  v_next uuid;
begin
  if v_user <> me and c.created_by is distinct from me then
    perform private.require_chat_admin(c.id);
    if private.is_chat_admin(c.id, v_user) then
      raise exception 'Администратора убирает создатель' using errcode = '42501';
    end if;
  end if;
  delete from public.chat_members where chat_id = c.id and user_id = v_user;
  -- Создатель ушёл — группа не остаётся без хозяина: им становится
  -- администратор, а если его нет, самый давний участник.
  if v_user = c.created_by then
    select m.user_id into v_next from public.chat_members m
    where m.chat_id = c.id order by m.is_admin desc, m.created_at, m.id limit 1;
    if v_next is not null then
      update public.chats set created_by = v_next where id = c.id;
    end if;
  end if;
end;
$$;

-- p: {chat_id, reset?}. Код входа: двести человек по одному не добавить.
-- Новый код закрывает вход по старому.
create function public.chat_group_code(p jsonb)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
  v_code text;
begin
  perform private.require_chat_admin(c.id);
  if c.invite_code is not null
     and not coalesce((p ->> 'reset')::boolean, false) then
    return c.invite_code;
  end if;
  v_code := private.new_invite_code();
  update public.chats set invite_code = v_code where id = c.id;
  return v_code;
end;
$$;

-- p: {code}. Группа этажа пускает только сотрудников магазинов, обычная —
-- любого, кому дали код. Неверный код возвращает null, а не ошибку: ошибка
-- откатила бы и запись о попытке, и перебор остался бы без счёта.
create function public.chat_join(p jsonb)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_code text := upper(btrim(p ->> 'code'));
  c public.chats;
begin
  perform pg_advisory_xact_lock(hashtextextended('phone_lookup' || me::text, 0));
  if (select count(*) from private.phone_lookups l
      where l.user_id = me and l.kind = 'code'
        and l.created_at > now() - interval '1 hour') >= 20
  then
    raise exception 'lookup_too_often' using errcode = '22023';
  end if;
  insert into private.phone_lookups (user_id, kind) values (me, 'code');

  select * into c from public.chats
  where kind in ('group', 'floor') and invite_code = v_code;
  if c.id is null then
    return null;
  end if;
  if c.kind = 'floor' then
    return public.chat_floor_join(p);
  end if;
  perform private.add_chat_member(c.id, me);
  return c.id;
end;
$$;

-- -------------------------------------------------------------------------
-- Закреплённое сообщение
-- -------------------------------------------------------------------------

-- p: {chat_id, message_id?}. Без message_id — открепить. В группе закрепляет
-- администратор, в личном чате и чате магазина — любой, кроме покупателя.
create function public.chat_pin(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.chats := private.require_chat_member((p ->> 'chat_id')::uuid);
  v_message uuid := (p ->> 'message_id')::uuid;
begin
  if c.kind in ('group', 'floor') then
    perform private.require_chat_admin(c.id);
  elsif c.kind = 'customer' and c.buyer_id = auth.uid() then
    raise exception 'Закрепляет магазин' using errcode = '42501';
  end if;
  if v_message is not null and not exists (
    select 1 from public.chat_messages where id = v_message and chat_id = c.id
  ) then
    raise exception 'Нет такого сообщения' using errcode = '22023';
  end if;
  update public.chats set pinned_message_id = v_message where id = c.id;
end;
$$;

-- -------------------------------------------------------------------------
-- Правка и удаление своего сообщения
-- -------------------------------------------------------------------------

alter table public.chat_messages
  add column edited_at timestamptz,
  add column deleted_at timestamptz;

-- Превью чата хранит текст последнего сообщения: правим и его.
create function private.refresh_chat_preview(p_chat uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.chats c
  set last_message = case when c.ttl_seconds is null then left(x.body, 200) end
  from (
    select body from public.chat_messages
    where chat_id = p_chat order by created_at desc limit 1
  ) x
  where c.id = p_chat
$$;
revoke execute on function private.refresh_chat_preview(uuid) from public;

-- p: {id, body}. Только свой текст и только двое суток: старую
-- договорённость задним числом не переписать.
create function public.chat_message_edit(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  m public.chat_messages;
begin
  update public.chat_messages
  set body = btrim(p ->> 'body'), edited_at = now()
  where id = (p ->> 'id')::uuid and sender_id = me and kind = 'text'
    and deleted_at is null and created_at > now() - interval '48 hours'
    and chat_id in (select private.user_chat_ids())
  returning * into m;
  if m.id is null then
    raise exception 'Сообщение не изменить' using errcode = '42501';
  end if;
  perform private.refresh_chat_preview(m.chat_id);
end;
$$;

-- p: {id}. Строка остаётся со статусом «удалено»: видно, что сообщение
-- было. Своё — двое суток, в группе администратор убирает и чужое.
create function public.chat_message_delete(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  m public.chat_messages;
begin
  select x.* into m from public.chat_messages x
  where x.id = (p ->> 'id')::uuid
    and x.chat_id in (select private.user_chat_ids());
  if m.deleted_at is not null then
    return;
  end if;
  -- Карточка товара и сделка — уже документы, их не стереть.
  if m.id is null or m.kind in ('offer', 'deal') or not (
    (m.sender_id = me and m.created_at > now() - interval '48 hours')
    or exists (
      select 1 from public.chats c
      where c.id = m.chat_id and c.kind in ('group', 'floor')
        and private.is_chat_admin(c.id, me))
  ) then
    raise exception 'Сообщение не удалить' using errcode = '42501';
  end if;
  update public.chat_messages
  set deleted_at = now(), body = 'Сообщение удалено', kind = 'text',
      meta = null, reply_to = null
  where id = m.id;
  delete from public.chat_reactions where message_id = m.id;
  update public.chats set pinned_message_id = null
  where id = m.chat_id and pinned_message_id = m.id;
  perform private.refresh_chat_preview(m.chat_id);
end;
$$;

-- -------------------------------------------------------------------------
-- Отметки на сообщениях
-- -------------------------------------------------------------------------

-- Вместо сотни «ок» в большой группе. Рисунки свои, коды — словами.
create table public.chat_reactions (
  id uuid primary key,
  chat_id uuid not null references public.chats (id) on delete cascade,
  message_id uuid not null references public.chat_messages (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  code text not null
    check (code in ('heart', 'like', 'done', 'fire', 'smile', 'question')),
  created_at timestamptz not null default now(),
  unique (message_id, user_id)
);
alter table public.chat_reactions enable row level security;
create index chat_reactions_chat on public.chat_reactions (chat_id);
create policy chat_reactions_select on public.chat_reactions for select
  to authenticated using (chat_id in (select private.user_chat_ids()));
grant select on public.chat_reactions to authenticated;

-- p: {id, message_id, code?}. Без code — снять свою отметку.
create function public.chat_react(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_message uuid := (p ->> 'message_id')::uuid;
  v_chat uuid;
begin
  select x.chat_id into v_chat from public.chat_messages x
  where x.id = v_message and x.deleted_at is null
    and x.chat_id in (select private.user_chat_ids());
  -- Сообщение уже исчезло или удалено: отмечать нечего.
  if v_chat is null then
    return;
  end if;
  if p ->> 'code' is null then
    delete from public.chat_reactions
    where message_id = v_message and user_id = me;
    return;
  end if;
  insert into public.chat_reactions (id, chat_id, message_id, user_id, code)
  values ((p ->> 'id')::uuid, v_chat, v_message, me, p ->> 'code')
  on conflict (message_id, user_id) do update set code = excluded.code;
end;
$$;

-- -------------------------------------------------------------------------
-- Личное: закреплён ли чат, без звука, докуда прочитан
-- -------------------------------------------------------------------------

-- Отдельно от chat_members: строку участника получают все, а настройки
-- видит только их хозяин. id — тот же, что у участника: телефон знает его
-- заранее, и запись без сети не создаёт вторую строку.
create table public.chat_prefs (
  id uuid primary key references public.chat_members (id) on delete cascade,
  chat_id uuid not null references public.chats (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  pinned_at timestamptz,
  muted boolean not null default false,
  read_at timestamptz
);
alter table public.chat_prefs enable row level security;
create index chat_prefs_user on public.chat_prefs (user_id);
create policy chat_prefs_select on public.chat_prefs for select
  to authenticated using (user_id = (select auth.uid()));
grant select on public.chat_prefs to authenticated;

-- p: {chat_id, pinned?, muted?}
create function public.chat_prefs_set(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
begin
  insert into public.chat_prefs (id, chat_id, user_id, pinned_at, muted)
  select m.id, m.chat_id, me,
         case when (p ->> 'pinned')::boolean then now() end,
         coalesce((p ->> 'muted')::boolean, false)
  from public.chat_members m
  where m.chat_id = (p ->> 'chat_id')::uuid and m.user_id = me
  on conflict (id) do update set
    pinned_at = case when not p ? 'pinned' then public.chat_prefs.pinned_at
                     else excluded.pinned_at end,
    muted = case when not p ? 'muted' then public.chat_prefs.muted
                 else excluded.muted end;
end;
$$;

-- Прочитал человек — знать об этом сразу нужно только его телефонам. Общая
-- отметка (две галочки) в большой группе обновляется не чаще раза в минуту:
-- иначе одно сообщение на двести человек — сорок тысяч строк синхронизации.
create or replace function public.chat_mark_read(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  v_chat uuid := (p ->> 'chat_id')::uuid;
  v_at timestamptz := least((p ->> 'read_at')::timestamptz, now());
  v_big boolean;
begin
  insert into public.chat_prefs (id, chat_id, user_id, read_at)
  select m.id, m.chat_id, me, v_at from public.chat_members m
  where m.chat_id = v_chat and m.user_id = me
  on conflict (id) do update
    set read_at = greatest(
      coalesce(public.chat_prefs.read_at, '-infinity'), excluded.read_at);

  select count(*) > 30 into v_big from (
    select 1 from public.chat_members where chat_id = v_chat limit 31
  ) x;
  update public.chat_members
  set last_read_at = greatest(coalesce(last_read_at, '-infinity'), v_at)
  where chat_id = v_chat and user_id = me
    and (not v_big or last_read_at is null
         or last_read_at < v_at - interval '1 minute');
end;
$$;

-- -------------------------------------------------------------------------
-- Отправка: «пишут только администраторы»
-- -------------------------------------------------------------------------

create function private.guard_admins_only()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if exists (
    select 1 from public.chats c where c.id = new.chat_id and c.admins_only
  ) and not private.is_chat_admin(new.chat_id, new.sender_id) then
    raise exception 'Пишут только администраторы' using errcode = '42501';
  end if;
  return new;
end;
$$;
create trigger guard_admins_only before insert on public.chat_messages
  for each row execute function private.guard_admins_only();

-- -------------------------------------------------------------------------
-- Права и публикация
-- -------------------------------------------------------------------------

do $$
declare
  f text;
begin
  foreach f in array array[
    'set_my_nickname(text)',
    'chat_find_by_nickname(text)',
    'chat_group_admin(jsonb)',
    'chat_group_code(jsonb)',
    'chat_join(jsonb)',
    'chat_pin(jsonb)',
    'chat_message_edit(jsonb)',
    'chat_message_delete(jsonb)',
    'chat_react(jsonb)',
    'chat_prefs_set(jsonb)'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;

alter publication powersync add table
  public.chat_reactions,
  public.chat_prefs;
