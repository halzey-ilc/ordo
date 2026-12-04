-- 0003_init_rls: Row Level Security на всех таблицах.
--
-- Модель доступа:
--   * пользователь видит только организации, где у него активное членство;
--   * владелец и администратор видят все точки организации, продавец —
--     только свои (membership_locations);
--   * себестоимость и закупка (*_costs) и расходы — только владельцу и
--     администратору с правом {"finance": true};
--   * каталог меняют владелец и администратор, продавец только читает;
--   * продавец не списывает и не корректирует остатки вручную;
--   * DELETE-политик нет нигде: удаление запрещено (см. 0002).
--
-- Функции доступа возвращают множества id и вызываются в политиках как
-- `org_id in (select private.user_org_ids())`: так Postgres считает их один
-- раз на запрос, а не на каждую строку.

-- -------------------------------------------------------------------------
-- Функции доступа
-- -------------------------------------------------------------------------

create function private.user_org_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.memberships
  where user_id = auth.uid() and is_active
$$;

create function private.manager_org_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.memberships
  where user_id = auth.uid() and is_active and role in ('owner', 'admin')
$$;

create function private.owner_org_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.memberships
  where user_id = auth.uid() and is_active and role = 'owner'
$$;

-- Финансы: владелец всегда, администратор — если владелец дал право.
create function private.finance_org_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select org_id from public.memberships
  where user_id = auth.uid() and is_active
    and (
      role = 'owner'
      or (role = 'admin' and coalesce((permissions ->> 'finance')::boolean, false))
    )
$$;

-- Точки, доступные пользователю: все точки для владельца и администратора,
-- назначенные — для продавца.
create function private.user_location_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select l.id
  from public.locations l
  join public.memberships m on m.org_id = l.org_id
  where m.user_id = auth.uid() and m.is_active and m.role in ('owner', 'admin')
  union
  select ml.location_id
  from public.membership_locations ml
  join public.memberships m on m.id = ml.membership_id
  where m.user_id = auth.uid() and m.is_active
$$;

-- Функции private по умолчанию исполняемы всеми (PUBLIC). Закрываем все и
-- открываем роли authenticated только функции доступа для политик.
revoke execute on all functions in schema private from public;
alter default privileges in schema private revoke execute on functions from public;
grant usage on schema private to authenticated;
grant execute on function
  private.user_org_ids(),
  private.manager_org_ids(),
  private.owner_org_ids(),
  private.finance_org_ids(),
  private.user_location_ids()
to authenticated;

-- -------------------------------------------------------------------------
-- RLS включён на всех таблицах public, включая «на будущее»
-- -------------------------------------------------------------------------

do $$
declare
  t record;
begin
  for t in select tablename from pg_tables where schemaname = 'public'
  loop
    execute format('alter table public.%I enable row level security', t.tablename);
  end loop;
end;
$$;

-- -------------------------------------------------------------------------
-- Организация и доступ
-- -------------------------------------------------------------------------

create policy organizations_select on public.organizations for select
  to authenticated using (id in (select private.user_org_ids()));
create policy organizations_update on public.organizations for update
  to authenticated using (id in (select private.owner_org_ids()));

create policy profiles_select on public.profiles for select
  to authenticated using (
    id = (select auth.uid())
    or id in (
      select user_id from public.memberships
      where org_id in (select private.user_org_ids())
    )
  );
create policy profiles_update on public.profiles for update
  to authenticated using (id = (select auth.uid()));

create policy memberships_select on public.memberships for select
  to authenticated using (
    user_id = (select auth.uid())
    or org_id in (select private.manager_org_ids())
  );
create policy memberships_insert on public.memberships for insert
  to authenticated with check (org_id in (select private.owner_org_ids()));
create policy memberships_update on public.memberships for update
  to authenticated using (org_id in (select private.owner_org_ids()));

create policy membership_locations_select on public.membership_locations
  for select to authenticated
  using (membership_id in (select id from public.memberships));
create policy membership_locations_insert on public.membership_locations
  for insert to authenticated
  with check (org_id in (select private.owner_org_ids()));
create policy membership_locations_update on public.membership_locations
  for update to authenticated
  using (org_id in (select private.owner_org_ids()));

create policy devices_select on public.devices for select
  to authenticated using (
    user_id = (select auth.uid())
    or org_id in (select private.manager_org_ids())
  );
create policy devices_insert on public.devices for insert
  to authenticated with check (
    user_id = (select auth.uid())
    and org_id in (select private.user_org_ids())
  );
create policy devices_update on public.devices for update
  to authenticated using (
    user_id = (select auth.uid())
    or org_id in (select private.manager_org_ids())
  );

create policy invitations_all on public.invitations for all
  to authenticated
  using (org_id in (select private.manager_org_ids()))
  with check (org_id in (select private.manager_org_ids()));

create policy notification_settings_all on public.notification_settings
  for all to authenticated
  using (
    user_id = (select auth.uid())
    and org_id in (select private.user_org_ids())
  )
  with check (
    user_id = (select auth.uid())
    and org_id in (select private.user_org_ids())
  );

create policy subscriptions_select on public.subscriptions for select
  to authenticated using (org_id in (select private.owner_org_ids()));

-- -------------------------------------------------------------------------
-- Каталог и справочники: читают все участники, меняют руководители
-- -------------------------------------------------------------------------

do $$
declare
  t text;
begin
  foreach t in array array[
    'locations', 'categories', 'products', 'product_variants',
    'custom_fields', 'fx_rates'
  ]
  loop
    execute format(
      'create policy %1$s_select on public.%1$I for select to authenticated
         using (org_id in (select private.user_org_ids()))',
      t
    );
    execute format(
      'create policy %1$s_insert on public.%1$I for insert to authenticated
         with check (org_id in (select private.manager_org_ids()))',
      t
    );
    execute format(
      'create policy %1$s_update on public.%1$I for update to authenticated
         using (org_id in (select private.manager_org_ids()))
         with check (org_id in (select private.manager_org_ids()))',
      t
    );
  end loop;
end;
$$;

-- Клиенты и поставщики общие для всех точек организации.
create policy contacts_select on public.contacts for select
  to authenticated using (org_id in (select private.user_org_ids()));
create policy contacts_insert on public.contacts for insert
  to authenticated with check (org_id in (select private.user_org_ids()));
create policy contacts_update on public.contacts for update
  to authenticated
  using (org_id in (select private.user_org_ids()))
  with check (org_id in (select private.user_org_ids()));

-- -------------------------------------------------------------------------
-- Операции точки: видны и доступны тем, у кого есть эта точка
-- -------------------------------------------------------------------------

do $$
declare
  t text;
  rule text := 'org_id in (select private.user_org_ids())
                and location_id in (select private.user_location_ids())';
begin
  foreach t in array array[
    'serial_units', 'receipts', 'write_offs', 'inventories', 'shifts',
    'sales', 'trade_ins', 'refunds', 'debts'
  ]
  loop
    execute format(
      'create policy %1$s_select on public.%1$I for select to authenticated
         using (%2$s)',
      t, rule
    );
    execute format(
      'create policy %1$s_insert on public.%1$I for insert to authenticated
         with check (%2$s)',
      t, rule
    );
    execute format(
      'create policy %1$s_update on public.%1$I for update to authenticated
         using (%2$s) with check (%2$s)',
      t, rule
    );
  end loop;
end;
$$;

-- Перемещение видно обеим точкам: отправителю и получателю.
create policy transfers_select on public.transfers for select
  to authenticated using (
    org_id in (select private.user_org_ids())
    and (
      from_location_id in (select private.user_location_ids())
      or to_location_id in (select private.user_location_ids())
    )
  );
create policy transfers_insert on public.transfers for insert
  to authenticated with check (
    org_id in (select private.user_org_ids())
    and from_location_id in (select private.user_location_ids())
  );
create policy transfers_update on public.transfers for update
  to authenticated using (
    org_id in (select private.user_org_ids())
    and (
      from_location_id in (select private.user_location_ids())
      or to_location_id in (select private.user_location_ids())
    )
  );

-- Остатки — только чтение: пишет их триггер из движений.
create policy stock_balances_select on public.stock_balances for select
  to authenticated using (
    org_id in (select private.user_org_ids())
    and location_id in (select private.user_location_ids())
  );

-- Движения: продавец создаёт движения продаж, приходов и возвратов, но не
-- списания и не корректировки ревизии — это ручное изменение остатка.
create policy stock_movements_select on public.stock_movements for select
  to authenticated using (
    org_id in (select private.user_org_ids())
    and location_id in (select private.user_location_ids())
  );
create policy stock_movements_insert on public.stock_movements for insert
  to authenticated with check (
    org_id in (select private.user_org_ids())
    and location_id in (select private.user_location_ids())
    and (
      movement_type not in ('write_off', 'inventory_adjust')
      or org_id in (select private.manager_org_ids())
    )
  );

-- -------------------------------------------------------------------------
-- Строки документов: доступ наследуется от документа-родителя
-- -------------------------------------------------------------------------

-- Подзапрос к родителю сам проходит через RLS родителя, поэтому строка
-- видна ровно тогда, когда виден её документ.
do $$
declare
  item record;
begin
  for item in
    select * from (values
      ('sale_lines', 'sale_id', 'sales'),
      ('payments', 'sale_id', 'sales'),
      ('receipt_lines', 'receipt_id', 'receipts'),
      ('transfer_lines', 'transfer_id', 'transfers'),
      ('write_off_lines', 'write_off_id', 'write_offs'),
      ('inventory_lines', 'inventory_id', 'inventories'),
      ('refund_lines', 'refund_id', 'refunds'),
      ('installment_schedule', 'debt_id', 'debts'),
      ('debt_payments', 'debt_id', 'debts'),
      ('reminders', 'debt_id', 'debts')
    ) as v (child, fk, parent)
  loop
    execute format(
      'create policy %1$s_select on public.%1$I for select to authenticated
         using (%2$I in (select id from public.%3$I))',
      item.child, item.fk, item.parent
    );
    execute format(
      'create policy %1$s_insert on public.%1$I for insert to authenticated
         with check (%2$I in (select id from public.%3$I))',
      item.child, item.fk, item.parent
    );
    execute format(
      'create policy %1$s_update on public.%1$I for update to authenticated
         using (%2$I in (select id from public.%3$I))
         with check (%2$I in (select id from public.%3$I))',
      item.child, item.fk, item.parent
    );
  end loop;
end;
$$;

-- -------------------------------------------------------------------------
-- Финансы: себестоимость, закупка, расходы
-- -------------------------------------------------------------------------

do $$
declare
  t text;
begin
  foreach t in array array[
    'serial_unit_costs', 'variant_costs', 'receipt_line_costs',
    'stock_movement_costs', 'expenses'
  ]
  loop
    execute format(
      'create policy %1$s_select on public.%1$I for select to authenticated
         using (org_id in (select private.finance_org_ids()))',
      t
    );
    execute format(
      'create policy %1$s_insert on public.%1$I for insert to authenticated
         with check (org_id in (select private.finance_org_ids()))',
      t
    );
    execute format(
      'create policy %1$s_update on public.%1$I for update to authenticated
         using (org_id in (select private.finance_org_ids()))
         with check (org_id in (select private.finance_org_ids()))',
      t
    );
  end loop;
end;
$$;

-- Себестоимость строки чека пишет только сервер; люди с правом финансов
-- её читают.
create policy sale_line_costs_select on public.sale_line_costs for select
  to authenticated using (org_id in (select private.finance_org_ids()));

-- -------------------------------------------------------------------------
-- Контроль
-- -------------------------------------------------------------------------

create policy alerts_select on public.alerts for select
  to authenticated using (org_id in (select private.manager_org_ids()));
create policy alerts_update on public.alerts for update
  to authenticated
  using (org_id in (select private.manager_org_ids()))
  with check (org_id in (select private.manager_org_ids()));

-- Журнал видят руководители; записи о себестоимости и расходах — только
-- те, у кого есть право финансов.
create policy audit_log_select on public.audit_log for select
  to authenticated using (
    org_id in (select private.manager_org_ids())
    and (
      entity not in ('serial_unit_costs', 'variant_costs', 'expenses')
      or org_id in (select private.finance_org_ids())
    )
  );
-- Приложение может дописывать свои события (открыл денежный ящик и т.п.),
-- но только от своего имени.
create policy audit_log_insert on public.audit_log for insert
  to authenticated with check (
    org_id in (select private.user_org_ids())
    and actor_id = (select auth.uid())
  );

-- Таблицы «на будущее» (global_barcodes, marketplace_listings, online_orders,
-- b2b_orders, bargain_requests, bargain_offers, agent_rules, device_passports,
-- loyalty_accounts, fiscal_receipts): RLS включён, политик нет — доступ
-- закрыт всем, кроме сервисной роли, пока фичи не появятся.
