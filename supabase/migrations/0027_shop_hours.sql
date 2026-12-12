-- Часы работы магазина: покупатель на карте видит, открыт ли он сейчас.

alter table public.market_settings
  add column opens_at time,
  add column closes_at time,
  add constraint market_hours_both check ((opens_at is null) = (closes_at is null));

-- p: {org_id, opens_at, closes_at}, время «ЧЧ:ММ»; пусто — убрать.
create function public.market_set_hours(p jsonb)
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
  insert into public.market_settings (org_id, opens_at, closes_at)
  values (org, nullif(p ->> 'opens_at', '')::time, nullif(p ->> 'closes_at', '')::time)
  on conflict (org_id) do update
    set opens_at = excluded.opens_at, closes_at = excluded.closes_at;
end;
$$;

create function public.market_hours()
returns table (org_id uuid, opens_at text, closes_at text)
language sql
stable
security definer
set search_path = ''
as $$
  select s.org_id, to_char(s.opens_at, 'HH24:MI'), to_char(s.closes_at, 'HH24:MI')
  from public.market_settings s
  where auth.uid() is not null and s.opens_at is not null
    and (s.showcase_enabled or s.org_id in (select private.manager_org_ids()))
$$;

revoke execute on function public.market_set_hours(jsonb) from public, anon;
revoke execute on function public.market_hours() from public, anon;
grant execute on function public.market_set_hours(jsonb) to authenticated;
grant execute on function public.market_hours() to authenticated;
