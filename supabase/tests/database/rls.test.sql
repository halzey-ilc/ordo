-- Права доступа (RLS) от лица владельца, продавца, администратора и
-- постороннего. Работает на сид-данных; всё откатывается в конце.
begin;
create extension if not exists pgtap with schema extensions;
select plan(24);

-- Чек с себестоимостью, чтобы было что прятать от продавца.
insert into public.sales (id, org_id, location_id, status, subtotal_minor, total_minor)
values ('b1000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
        '30000000-0000-0000-0000-000000000001', 'completed', 90000, 90000);
insert into public.sale_lines (org_id, sale_id, variant_id, qty, unit_price_minor, total_minor)
values ('20000000-0000-0000-0000-000000000001', 'b1000000-0000-0000-0000-000000000001',
        '70000000-0000-0000-0000-000000000004', 1, 90000, 90000);

-- Вход от имени пользователя: роль authenticated + sub в JWT.
create function pg_temp.login(uid uuid)
returns void
language plpgsql
as $$
begin
  perform set_config('request.jwt.claims',
                     json_build_object('sub', uid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end;
$$;

-- ---------------------------------------------------------------- Продавец

select pg_temp.login('10000000-0000-0000-0000-000000000002');

select is((select count(*)::int from public.organizations), 1,
  'продавец видит свою организацию');
select is((select count(*)::int from public.product_variants), 5,
  'продавец видит каталог');
select is((select count(*)::int from public.serial_units), 3,
  'продавец видит телефоны только своей точки (ЦУМ), не Old Bishkek');
select is((select count(*)::int from public.serial_unit_costs), 0,
  'продавец не видит себестоимость телефонов');
select is((select count(*)::int from public.variant_costs), 0,
  'продавец не видит себестоимость аксессуаров');
select is((select count(*)::int from public.sale_line_costs), 0,
  'продавец не видит себестоимость в чеках');
select is((select count(*)::int from public.sale_lines), 1,
  'но видит сами строки чеков своей точки');
select is((select count(*)::int from public.alerts) + (select count(*)::int from public.audit_log), 0,
  'продавец не видит тревоги и журнал');

select throws_ok(
  $$ insert into public.stock_movements (org_id, location_id, variant_id, qty, movement_type,
                                         doc_type, doc_id)
     values ('20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001',
             '70000000-0000-0000-0000-000000000004', -1, 'sale', 'sale', gen_random_uuid()) $$,
  '42501', null, 'движение склада — только документом, не напрямую'
);
select throws_ok(
  $$ update public.payments set amount_minor = 1 $$,
  '42501', null, 'продавец не правит оплаты напрямую'
);
select throws_ok(
  $$ insert into public.refunds (org_id, sale_id, location_id, method, amount_minor)
     values ('20000000-0000-0000-0000-000000000001', 'b1000000-0000-0000-0000-000000000001',
             '30000000-0000-0000-0000-000000000001', 'cash', 90000) $$,
  '42501', null, 'возврат без документа не проходит'
);
select throws_ok(
  $$ insert into public.stock_movements (org_id, location_id, variant_id, qty, movement_type,
                                         doc_type, doc_id)
     values ('20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001',
             '70000000-0000-0000-0000-000000000004', -5, 'write_off', 'write_off',
             gen_random_uuid()) $$,
  '42501', null, 'продавец не может списать товар вручную'
);
select throws_ok(
  $$ insert into public.sales (org_id, location_id) values
     ('20000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000002') $$,
  '42501', null, 'продавец не может пробить чек в чужой точке'
);

update public.product_variants set sale_price_minor = 1, min_price_minor = 1
where id = '70000000-0000-0000-0000-000000000001';
select pg_temp.login('10000000-0000-0000-0000-000000000001');
select is(
  (select sale_price_minor from public.product_variants
   where id = '70000000-0000-0000-0000-000000000001'),
  6799000::bigint, 'продавец не может поменять цену в каталоге'
);

select pg_temp.login('10000000-0000-0000-0000-000000000002');
select throws_ok(
  $$ delete from public.sales where id = 'b1000000-0000-0000-0000-000000000001' $$,
  '42501', null, 'продавец не может удалить чек'
);

-- ---------------------------------------------------------------- Владелец

select pg_temp.login('10000000-0000-0000-0000-000000000001');

select is((select count(*)::int from public.serial_units), 4,
  'владелец видит телефоны всех точек');
select is((select count(*)::int from public.serial_unit_costs), 4,
  'владелец видит себестоимость');
select is((select count(*)::int from public.sale_line_costs), 1,
  'владелец видит себестоимость в чеках');
select ok((select count(*) from public.audit_log) > 0,
  'владелец видит журнал действий');

-- ---------------------------------------------------------------- Посторонний

select pg_temp.login('10000000-0000-0000-0000-000000000003');

select is(
  (select count(*)::int from public.organizations)
  + (select count(*)::int from public.products)
  + (select count(*)::int from public.serial_units)
  + (select count(*)::int from public.sales),
  0, 'пользователь без членства не видит ничего'
);

-- ---------------------------------------------------------------- Администратор

reset role;
insert into public.memberships (org_id, user_id, role) values
  ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000003', 'admin');
select pg_temp.login('10000000-0000-0000-0000-000000000003');

select is((select count(*)::int from public.serial_units), 4,
  'администратор видит все точки');
select is((select count(*)::int from public.serial_unit_costs), 0,
  'администратор без права финансов не видит себестоимость');

reset role;
update public.memberships set permissions = '{"finance": true}'
where user_id = '10000000-0000-0000-0000-000000000003';
select pg_temp.login('10000000-0000-0000-0000-000000000003');
select is((select count(*)::int from public.serial_unit_costs), 4,
  'администратор с правом финансов видит себестоимость');

-- ---------------------------------------------------------------- Аноним

reset role;
set local role anon;
select throws_ok('select count(*) from public.products', '42501', null,
  'без входа таблицы закрыты правами (0034)');

reset role;
select * from finish();
rollback;
