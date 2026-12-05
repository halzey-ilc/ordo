-- Приглашение сотрудника: владелец или администратор создаёт одноразовый код,
-- новый пользователь вводит его (или сканирует QR) и становится участником.

-- Код из 10 символов без похожих букв (нет I, L, O, U): его удобно
-- продиктовать. 32^10 вариантов и срок 24 часа делают подбор бессмысленным.
create function private.new_invite_code()
returns text
language plpgsql
volatile
set search_path = ''
as $$
declare
  alphabet constant text := '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  bytes bytea := extensions.gen_random_bytes(10);
  code text := '';
begin
  for i in 0..9 loop
    -- 256 делится на 32 без остатка: распределение равномерное.
    code := code || substr(alphabet, (get_byte(bytes, i) % 32) + 1, 1);
  end loop;
  return code;
end;
$$;

create function private.invite_hash(p_code text)
returns text
language sql
immutable
set search_path = ''
as $$
  select encode(sha256(convert_to(upper(btrim(p_code)), 'UTF8')), 'hex')
$$;

revoke execute on function private.new_invite_code() from public;
revoke execute on function private.invite_hash(text) from public;

-- Возвращает код открытым текстом один раз: в базе остаётся только хеш.
create function public.create_invitation(
  p_org_id uuid,
  p_role text,
  p_location_ids uuid[]
)
returns table (code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  my_role text;
  locs uuid[] := coalesce(p_location_ids, '{}');
  new_code text := private.new_invite_code();
  expiry timestamptz := now() + interval '24 hours';
begin
  if uid is null then
    raise exception 'Нужен вход' using errcode = '42501';
  end if;
  select m.role into my_role
  from public.memberships m
  where m.org_id = p_org_id and m.user_id = uid and m.is_active;
  -- Администратор приглашает только продавцов: иначе он мог бы раздать
  -- права, которых владелец ему не давал.
  if my_role is null or my_role = 'seller'
     or (my_role = 'admin' and p_role <> 'seller') then
    raise exception 'Нет прав приглашать' using errcode = '42501';
  end if;
  if p_role not in ('admin', 'seller') then
    raise exception 'invalid_role' using errcode = 'P0001';
  end if;
  if p_role = 'seller' and cardinality(locs) = 0 then
    raise exception 'no_locations' using errcode = 'P0001';
  end if;
  if exists (
    select 1 from unnest(locs) as l(id)
    where not exists (
      select 1 from public.locations x
      where x.id = l.id and x.org_id = p_org_id and x.is_active
    )
  ) then
    raise exception 'foreign_location' using errcode = 'P0001';
  end if;

  insert into public.invitations
    (org_id, role, location_ids, token_hash, expires_at, created_by)
  values
    (p_org_id, p_role, locs, private.invite_hash(new_code), expiry, uid);
  return query select new_code, expiry;
end;
$$;

-- Атомарно: участник без точек или использованный дважды код невозможны.
create function public.accept_invitation(
  p_code text,
  p_full_name text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  inv public.invitations;
  membership uuid;
  existing_org uuid;
begin
  if uid is null then
    raise exception 'Нужен вход' using errcode = '42501';
  end if;

  select * into inv
  from public.invitations i
  where i.token_hash = private.invite_hash(p_code)
  for update;

  if inv.id is null then
    raise exception 'invite_not_found' using errcode = 'P0001';
  end if;
  -- Повтор того же вызова после обрыва связи: код уже принят этим
  -- пользователем, возвращаем тот же магазин.
  if inv.used_by = uid then
    return inv.org_id;
  end if;
  if inv.used_at is not null then
    raise exception 'invite_used' using errcode = 'P0001';
  end if;
  if inv.expires_at < now() then
    raise exception 'invite_expired' using errcode = 'P0001';
  end if;

  -- В Релизе 1 у пользователя один магазин.
  select m.org_id into existing_org
  from public.memberships m
  where m.user_id = uid and m.is_active
  limit 1;
  if existing_org is not null then
    raise exception 'already_member' using errcode = 'P0001';
  end if;

  -- Бывший сотрудник, которого вернули: оживляем прежнее членство.
  insert into public.memberships (org_id, user_id, role)
  values (inv.org_id, uid, inv.role)
  on conflict (org_id, user_id)
    do update set role = excluded.role, is_active = true, permissions = '{}'
  returning id into membership;

  delete from public.membership_locations where membership_id = membership;
  insert into public.membership_locations (org_id, membership_id, location_id)
  select inv.org_id, membership, l.id
  from public.locations l
  where l.id = any (inv.location_ids) and l.org_id = inv.org_id;

  update public.invitations
  set used_at = now(), used_by = uid
  where id = inv.id;

  if nullif(btrim(p_full_name), '') is not null then
    update public.profiles set full_name = btrim(p_full_name) where id = uid;
  end if;
  return inv.org_id;
end;
$$;

revoke execute on function public.create_invitation(uuid, text, uuid[])
  from public, anon;
grant execute on function public.create_invitation(uuid, text, uuid[])
  to authenticated;
revoke execute on function public.accept_invitation(text, text)
  from public, anon;
grant execute on function public.accept_invitation(text, text)
  to authenticated;
