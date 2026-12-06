-- Лента журнала для владельца: кто, когда и что поменял.
--
-- Журнал хранит строки целиком (до и после), на телефон его не
-- синхронизируем: лента читается онлайн страницами, и в каждой записи
-- только изменённые поля.

create function private.audit_changes(p_before jsonb, p_after jsonb)
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select coalesce(jsonb_object_agg(k, jsonb_build_array(p_before -> k, p_after -> k)), '{}')
  from (
    select key as k from jsonb_each(coalesce(p_after, p_before))
  ) keys
  where k not in ('id', 'org_id', 'created_at', 'updated_at', 'created_by')
    and (p_before -> k) is distinct from (p_after -> k)
    and not (p_before is null and p_after -> k = 'null'::jsonb)
    and not (p_after is null and p_before -> k = 'null'::jsonb)
$$;

-- p_before — курсор: записи старше него. Финансовые записи (себестоимость,
-- расходы) — только с правом финансов, как в политике audit_log_select.
create function public.audit_feed(
  p_org uuid,
  p_before timestamptz default null,
  p_limit integer default 50
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_org not in (select private.manager_org_ids()) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  return coalesce((
    select jsonb_agg(row_to_json(t) order by t.created_at desc)
    from (
      select a.id, a.created_at, a.action, a.entity, a.entity_id,
             coalesce(nullif(btrim(pr.full_name), ''), pr.phone) as actor,
             private.audit_changes(a.before, a.after) as changes
      from public.audit_log a
      left join public.profiles pr on pr.id = a.actor_id
      where a.org_id = p_org
        and (p_before is null or a.created_at < p_before)
        and (
          a.entity not in ('serial_unit_costs', 'variant_costs', 'expenses')
          or p_org in (select private.finance_org_ids())
        )
      order by a.created_at desc
      limit least(greatest(coalesce(p_limit, 50), 1), 200)
    ) t
  ), '[]'::jsonb);
end;
$$;

revoke all on function public.audit_feed(uuid, timestamptz, integer) from public, anon;
grant execute on function public.audit_feed(uuid, timestamptz, integer) to authenticated;
