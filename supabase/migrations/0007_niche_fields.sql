-- Кастомные поля ниши по умолчанию: новый магазин техники сразу получает
-- «Память» и «Цвет» у вариантов. Владелец потом меняет их как свои.

create function private.add_niche_fields(p_org uuid, p_niche text)
returns void
language sql
set search_path = ''
as $$
  insert into public.custom_fields
    (org_id, entity, key, label, field_type, options, sort_order)
  select p_org, f.entity, f.key, f.label, f.field_type, f.options::jsonb, f.sort_order
  from (values
    ('electronics', 'variant', 'memory_gb', 'Память, ГБ', 'select',
     '["64", "128", "256", "512", "1024"]', 1),
    ('electronics', 'variant', 'color', 'Цвет', 'text', '[]', 2)
  ) as f(niche, entity, key, label, field_type, options, sort_order)
  where f.niche = p_niche
  on conflict (org_id, entity, key) do nothing
$$;

revoke execute on function private.add_niche_fields(uuid, text) from public;

create or replace function public.create_organization(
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

  perform private.add_niche_fields(org, p_niche);

  if nullif(btrim(p_owner_name), '') is not null then
    update public.profiles set full_name = btrim(p_owner_name) where id = uid;
  end if;
  return org;
end;
$$;
