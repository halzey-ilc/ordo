-- Профиль с фото и группы, которые можно настроить: название, фото, состав.
--
-- Имя и фото человека в чате — снимок в chat_members: чужие профили на
-- телефон не идут (0019). Поэтому при смене профиля снимки обновляет сервер.

alter table public.profiles
  add column avatar_path text check (
    avatar_path is null
    or avatar_path ~ ('^' || id::text || '/[0-9a-f-]{36}\.jpg$')
  ),
  -- Покупатель сам решает, видит ли магазин его имя и фото. По умолчанию нет:
  -- в чате магазина он «Покупатель», как и раньше.
  add column show_to_shops boolean not null default false;

alter table public.chat_members add column avatar_path text;
alter table public.chats add column photo_path text check (
  photo_path is null or photo_path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.jpg$'
);

-- -------------------------------------------------------------------------
-- Снимок имени и фото в участнике чата
-- -------------------------------------------------------------------------

create function private.fill_chat_member()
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
  else
    new.display_name := coalesce(new.display_name, nullif(btrim(person.full_name), ''));
    new.avatar_path := person.avatar_path;
  end if;
  return new;
end;
$$;
create trigger fill_chat_member before insert on public.chat_members
  for each row execute function private.fill_chat_member();

-- p: {full_name?, avatar_path?, show_to_shops?}. Нет ключа — поле не трогаем,
-- пустая строка в avatar_path убирает фото.
create function public.update_my_profile(p jsonb)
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
      show_to_shops = coalesce((p ->> 'show_to_shops')::boolean, show_to_shops)
  where id = me
  returning * into person;

  update public.chat_members m
  set avatar_path = case when m.is_buyer and not person.show_to_shops
        then null else person.avatar_path end,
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
-- Группы: название, фото, состав
-- -------------------------------------------------------------------------

create function private.require_group(p_chat uuid)
returns public.chats
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  c public.chats;
begin
  select * into c from public.chats
  where id = p_chat and kind = 'group'
    and id in (select private.user_chat_ids());
  if c.id is null then
    raise exception 'Нет доступа к группе' using errcode = '42501';
  end if;
  return c;
end;
$$;

-- p: {chat_id, title?, photo_path?}. Меняет любой участник, как в смене
-- принято: группа общая.
create function public.chat_group_update(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
  v_photo text := nullif(p ->> 'photo_path', '');
begin
  -- Фото — только из своей папки: чужой файл группе не подставить.
  if v_photo is not null and split_part(v_photo, '/', 1) <> auth.uid()::text then
    raise exception 'Чужое фото' using errcode = '42501';
  end if;
  update public.chats
  set title = coalesce(nullif(btrim(p ->> 'title'), ''), title),
      photo_path = case when p ? 'photo_path' then v_photo else photo_path end
  where id = c.id;
end;
$$;

-- p: {chat_id, member_ids: [uuid]}
create function public.chat_group_add(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
  v_members uuid[];
begin
  select coalesce(array_agg(distinct x::uuid), '{}') into v_members
  from jsonb_array_elements_text(coalesce(p -> 'member_ids', '[]')) as x;
  if exists (
    select 1 from unnest(v_members) as u
    where u not in (
      select m.user_id from public.memberships m
      where m.is_active and m.org_id in (select private.user_org_ids())
    )
  ) then
    raise exception 'Можно добавить только коллег' using errcode = '42501';
  end if;
  perform private.add_chat_member(c.id, u) from unnest(v_members) as u;
end;
$$;

-- p: {chat_id, user_id?}. Без user_id — выйти самому. Убрать другого может
-- тот, кто создал группу.
create function public.chat_group_remove(p jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  me uuid := private.require_user();
  c public.chats := private.require_group((p ->> 'chat_id')::uuid);
  v_user uuid := coalesce((p ->> 'user_id')::uuid, me);
begin
  if v_user <> me and c.created_by is distinct from me then
    raise exception 'Убрать может создатель группы' using errcode = '42501';
  end if;
  delete from public.chat_members where chat_id = c.id and user_id = v_user;
end;
$$;

drop function public.chat_contacts();
create function public.chat_contacts()
returns table (
  user_id uuid, full_name text, role text, org_name text, avatar_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  select distinct on (m.user_id)
         m.user_id, p.full_name, m.role, o.name, p.avatar_path
  from public.memberships m
  join public.profiles p on p.id = m.user_id
  join public.organizations o on o.id = m.org_id
  where m.is_active
    and m.org_id in (select private.user_org_ids())
    and m.user_id <> auth.uid()
  order by m.user_id, m.role
$$;

-- -------------------------------------------------------------------------
-- Файлы: закрытый бакет, путь <user_id>/<uuid>.jpg
-- -------------------------------------------------------------------------

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', false, 2097152, array['image/jpeg'])
on conflict (id) do nothing;

-- Фото видит тот, кто видит самого человека: коллега или собеседник.
create function private.can_see_avatar(p_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select split_part(p_name, '/', 1) = auth.uid()::text
    or exists (
      select 1 from public.chat_members m
      where m.avatar_path = p_name
        and m.chat_id in (select private.user_chat_ids()))
    or exists (
      select 1 from public.chats c
      where c.photo_path = p_name
        and c.id in (select private.user_chat_ids()))
    or exists (
      select 1 from public.profiles p
      join public.memberships m on m.user_id = p.id and m.is_active
      where p.avatar_path = p_name
        and m.org_id in (select private.user_org_ids()))
$$;
grant execute on function private.can_see_avatar(text) to authenticated;

create policy avatars_insert on storage.objects for insert
  to authenticated with check (
    bucket_id = 'avatars'
    and split_part(name, '/', 1) = (select auth.uid())::text
  );
create policy avatars_select on storage.objects for select
  to authenticated using (
    bucket_id = 'avatars' and private.can_see_avatar(name)
  );

-- -------------------------------------------------------------------------
-- Права
-- -------------------------------------------------------------------------

do $$
declare
  f text;
begin
  foreach f in array array[
    'update_my_profile(jsonb)',
    'chat_group_update(jsonb)',
    'chat_group_add(jsonb)',
    'chat_group_remove(jsonb)',
    'chat_contacts()'
  ] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end;
$$;
revoke execute on function private.require_group(uuid) from public;
