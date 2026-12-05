-- Онбординг: магазин, первая точка и владелец одним вызовом.

-- Атомарно: магазин без владельца или владелец без точки не появятся даже
-- при обрыве связи посреди запроса. Требует сети: регистрация — единственный
-- сценарий, который не работает офлайн.
create function public.create_organization(
  p_name text,
  p_niche text,
  p_location_name text,
  p_location_address text default null,
  p_owner_name text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  org uuid;
begin
  if uid is null then
    raise exception 'Нужен вход' using errcode = '42501';
  end if;
  -- В Релизе 1 у пользователя один магазин. Повторный вызов (двойной тап,
  -- повтор после таймаута) возвращает уже созданный магазин, а не второй.
  select m.org_id into org
  from public.memberships m
  where m.user_id = uid and m.is_active
  limit 1;
  if org is not null then
    return org;
  end if;

  insert into public.organizations (name, niche)
  values (btrim(p_name), p_niche)
  returning id into org;

  insert into public.locations (org_id, name, address)
  values (org, btrim(p_location_name), nullif(btrim(p_location_address), ''));

  insert into public.memberships (org_id, user_id, role)
  values (org, uid, 'owner');

  if nullif(btrim(p_owner_name), '') is not null then
    update public.profiles set full_name = btrim(p_owner_name) where id = uid;
  end if;
  return org;
end;
$$;

revoke execute on function public.create_organization(text, text, text, text, text)
  from public, anon;
grant execute on function public.create_organization(text, text, text, text, text)
  to authenticated;
