-- Регистрация с выбором «покупаю» или «магазин» и чат с человеком по его
-- номеру телефона (ADR 0013).

alter table public.profiles
  -- Что человек выбрал при первом входе. Прав это не даёт: доступ к магазину
  -- по-прежнему решает только memberships.
  add column account_kind text
    check (account_kind in ('buyer', 'seller')),
  add column findable_by_phone boolean not null default true;

-- Номер хранится и с плюсом, и без: сравниваем только цифры.
create index profiles_phone_digits_idx
  on public.profiles ((regexp_replace(phone, '\D', '', 'g')));

-- Кто кого искал по номеру. Нужна для ограничения перебора и чтобы найденному
-- человеку можно было написать. С телефона таблица недоступна.
create table private.phone_lookups (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  found_id uuid references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);
create index phone_lookups_user_idx
  on private.phone_lookups (user_id, created_at);
revoke all on private.phone_lookups from public, anon, authenticated;

-- Кому можно написать: коллеги, найденные по номеру и те, с кем уже есть
-- личный чат.
create function private.known_user_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select m.user_id from public.memberships m
  where m.is_active and m.org_id in (select private.user_org_ids())
  union
  select l.found_id from private.phone_lookups l
  where l.user_id = auth.uid() and l.found_id is not null
  union
  select other.user_id
  from public.chats c
  join public.chat_members mine on mine.chat_id = c.id
    and mine.user_id = auth.uid()
  join public.chat_members other on other.chat_id = c.id
    and other.user_id <> auth.uid()
  where c.kind = 'direct'
$$;
revoke execute on function private.known_user_ids() from public;
grant execute on function private.known_user_ids() to authenticated;

-- Поиск по полному номеру. Отдаёт только имя и фото. Нет такого человека и
-- «запретил себя искать» выглядят одинаково: ответ пустой.
create function public.chat_find_person(p_phone text)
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
      where l.user_id = me and l.created_at > now() - interval '1 hour') >= 20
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
revoke execute on function public.chat_find_person(text) from public, anon;
grant execute on function public.chat_find_person(text) to authenticated;

-- Коллеги с ролью и магазином; остальные знакомые — роль person.
create or replace function public.chat_contacts()
returns table (
  user_id uuid, full_name text, role text, org_name text, avatar_path text
)
language sql
stable
security definer
set search_path = ''
as $$
  with team as (
    select distinct on (m.user_id)
           m.user_id, p.full_name, m.role, o.name, p.avatar_path
    from public.memberships m
    join public.profiles p on p.id = m.user_id
    join public.organizations o on o.id = m.org_id
    where m.is_active
      and m.org_id in (select private.user_org_ids())
      and m.user_id <> auth.uid()
    order by m.user_id, m.role
  )
  select * from team
  union all
  select p.id, p.full_name, 'person', '', p.avatar_path
  from public.profiles p
  where p.id in (select private.known_user_ids())
    and p.id <> auth.uid()
    and p.id not in (select t.user_id from team t)
$$;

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
  -- Только знакомые: коллеги и те, чей номер известен.
  if exists (
    select 1 from unnest(v_members) as u
    where u not in (select private.known_user_ids())
  ) then
    raise exception 'Можно добавить только коллег и найденных по номеру' using errcode = '42501';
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

-- p: {chat_id, member_ids: [uuid]}
create or replace function public.chat_group_add(p jsonb)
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
    where u not in (select private.known_user_ids())
  ) then
    raise exception 'Можно добавить только коллег и найденных по номеру' using errcode = '42501';
  end if;
  perform private.add_chat_member(c.id, u) from unnest(v_members) as u;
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

create or replace function private.can_see_avatar(p_name text)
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
    or exists (
      select 1 from public.profiles p
      where p.avatar_path = p_name
        and p.id in (select private.known_user_ids()))
$$;
