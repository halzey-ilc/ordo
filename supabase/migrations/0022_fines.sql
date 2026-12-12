-- Штрафы продавцов: руководитель назначает, продавец видит свои и причину.
--
-- Это учётная запись, а не проводка: касса, долги и зарплата от неё не
-- меняются. Удержание — решение владельца за пределами приложения.
-- Сумму и причину после назначения не меняют: ошибся — отмени и назначь
-- заново, обе записи остаются в истории и в журнале.

create table public.fines (
  -- id приходит с устройства: повтор отправки не создаёт дубль (ADR 0002).
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations (id),
  membership_id uuid not null,
  alert_id uuid references public.alerts (id),
  reason text not null check (reason in (
    'cash_mismatch', 'price_below_min', 'sale_cancelled', 'shortage',
    'late', 'other'
  )),
  note text check (char_length(note) <= 300),
  amount_minor bigint not null check (amount_minor between 1 and 10000000),
  currency text not null default 'KGS',
  status text not null default 'active' check (status in ('active', 'cancelled')),
  cancelled_at timestamptz,
  cancelled_by uuid references public.profiles (id),
  created_by uuid references public.profiles (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  foreign key (org_id, membership_id)
    references public.memberships (org_id, id),
  check ((status = 'cancelled') = (cancelled_at is not null))
);
create index fines_org_idx on public.fines (org_id, created_at desc);
create index fines_member_idx on public.fines (membership_id, created_at desc);
-- Два руководителя без связи не накажут дважды за одно и то же.
create unique index fines_one_per_alert_idx
  on public.fines (alert_id, membership_id)
  where status = 'active' and alert_id is not null;

create function private.check_fine()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    if new.alert_id is not null and not exists (
      select 1 from public.alerts
      where id = new.alert_id and org_id = new.org_id
    ) then
      raise exception 'alert_not_found' using errcode = 'P0001';
    end if;
    return new;
  end if;
  if (new.org_id, new.membership_id, new.alert_id, new.reason, new.note,
      new.amount_minor, new.currency)
     is distinct from
     (old.org_id, old.membership_id, old.alert_id, old.reason, old.note,
      old.amount_minor, old.currency) then
    raise exception 'fine_is_final' using errcode = 'P0001';
  end if;
  if old.status = 'cancelled' and new.status <> 'cancelled' then
    raise exception 'fine_is_cancelled' using errcode = 'P0001';
  end if;
  -- Кто отменил, знает сервер, а не телефон.
  if old.status = 'active' and new.status = 'cancelled' then
    new.cancelled_by := coalesce(auth.uid(), new.cancelled_by);
  else
    new.cancelled_by := old.cancelled_by;
    new.cancelled_at := old.cancelled_at;
  end if;
  return new;
end;
$$;

create trigger check_fine before insert or update on public.fines
  for each row execute function private.check_fine();
create trigger set_updated_at before update on public.fines
  for each row execute function private.set_updated_at();
create trigger set_created_by before insert or update on public.fines
  for each row execute function private.set_created_by();
create trigger forbid_delete before delete on public.fines
  for each row execute function private.forbid_delete();
create trigger audit_row after insert or update or delete on public.fines
  for each row execute function private.audit_row();

alter table public.fines enable row level security;

create policy fines_select on public.fines for select to authenticated
  using (
    org_id in (select private.manager_org_ids())
    or membership_id in (
      select id from public.memberships
      where user_id = auth.uid() and is_active
    )
  );
-- Штрафуют только продавцов: руководители отвечают перед владельцем сами.
create policy fines_insert on public.fines for insert to authenticated
  with check (
    org_id in (select private.manager_org_ids())
    and membership_id in (
      select m.id from public.memberships m
      where m.org_id = fines.org_id and m.role = 'seller'
    )
  );
create policy fines_update on public.fines for update to authenticated
  using (org_id in (select private.manager_org_ids()))
  with check (org_id in (select private.manager_org_ids()));

alter publication powersync add table public.fines;
