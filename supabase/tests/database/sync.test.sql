-- Синхронизация: окно продаж 90 дней и состав публикации PowerSync.
begin;
create extension if not exists pgtap with schema extensions;
select plan(9);

insert into public.sales (id, org_id, location_id, status, subtotal_minor, total_minor,
                          created_by, created_at, updated_at)
values
  ('b1000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
   '30000000-0000-0000-0000-000000000001', 'completed', 100, 100,
   '10000000-0000-0000-0000-000000000002', now() - interval '91 days', now() - interval '91 days'),
  ('b1000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000001',
   '30000000-0000-0000-0000-000000000001', 'completed', 100, 100,
   '10000000-0000-0000-0000-000000000002', now() - interval '89 days', now() - interval '89 days');

select ok(
  (select bool_and(sync_recent) from public.sales where id::text like 'b1%'),
  'новая продажа попадает в окно синхронизации'
);

select is(private.expire_synced_sales(), 1, 'снимается флаг только у продаж старше 90 дней');

select is(
  (select sync_recent from public.sales where id = 'b1000000-0000-0000-0000-000000000001'),
  false, 'продажа старше 90 дней уходит с устройств'
);
select is(
  (select sync_recent from public.sales where id = 'b1000000-0000-0000-0000-000000000002'),
  true, 'продажа моложе 90 дней остаётся'
);
select is(
  (select created_by from public.sales where id = 'b1000000-0000-0000-0000-000000000001'),
  '10000000-0000-0000-0000-000000000002'::uuid,
  'служебная пометка не меняет автора продажи'
);
select ok(
  (select updated_at < now() - interval '90 days' from public.sales
   where id = 'b1000000-0000-0000-0000-000000000001'),
  'служебная пометка не меняет updated_at'
);
select is(
  (select count(*)::integer from public.audit_log
   where entity = 'sales' and entity_id = 'b1000000-0000-0000-0000-000000000001'
     and action = 'update'),
  0, 'служебная пометка не пишется в журнал'
);

update public.sales set note = 'правка' where id = 'b1000000-0000-0000-0000-000000000002';
select is(
  (select count(*)::integer from public.audit_log
   where entity = 'sales' and entity_id = 'b1000000-0000-0000-0000-000000000002'
     and action = 'update'),
  1, 'обычная правка продажи по-прежнему пишется в журнал'
);

select is(
  (select count(*)::integer from pg_publication_tables
   where pubname = 'powersync' and tablename in (
     'audit_log', 'stock_movements', 'stock_movement_costs', 'invitations', 'devices')),
  0, 'журнал, движения, приглашения и устройства не публикуются'
);

select * from finish();
rollback;
