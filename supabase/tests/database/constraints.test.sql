-- Ограничения и триггеры: IMEI, остатки, чеки, себестоимость, тревоги, журнал.
-- Работает на сид-данных (supabase/seed.sql); всё откатывается в конце.
begin;
create extension if not exists pgtap with schema extensions;
select plan(27);

-- Короткие имена для id из сида.
create temp table ids as select
  '20000000-0000-0000-0000-000000000001'::uuid as org,
  '30000000-0000-0000-0000-000000000001'::uuid as tsum,
  '70000000-0000-0000-0000-000000000001'::uuid as iphone128,
  '70000000-0000-0000-0000-000000000002'::uuid as iphone256,
  '70000000-0000-0000-0000-000000000004'::uuid as case_variant,
  '80000000-0000-0000-0000-000000000001'::uuid as unit1,
  '80000000-0000-0000-0000-000000000002'::uuid as unit2;

-- ---------------------------------------------------------------- IMEI

select ok(private.is_valid_imei('490154203237518'), 'верный IMEI проходит проверку Луна');
select ok(not private.is_valid_imei('490154203237519'), 'неверная контрольная цифра');
select ok(not private.is_valid_imei('49015420323751'), '14 цифр — не IMEI');

select throws_ok(
  $$ insert into public.serial_units (org_id, variant_id, location_id, imei1)
     select org, iphone128, tsum, '490154203237519' from ids $$,
  '23514', null, 'склад не принимает IMEI с неверной контрольной цифрой'
);

select throws_ok(
  $$ insert into public.serial_units (org_id, variant_id, location_id, imei1)
     select ids.org, iphone128, tsum, su.imei1
     from ids join public.serial_units su on su.id = ids.unit2 $$,
  '23505', null, 'тот же IMEI дважды на складе — отказ'
);

select throws_ok(
  $$ insert into public.serial_units (org_id, variant_id, location_id, imei1)
     select ids.org, iphone128, tsum, su.imei2
     from ids join public.serial_units su on su.id = ids.unit1 $$,
  '23505', null, 'imei1 новой единицы совпал с imei2 другой — отказ'
);

update public.serial_units set status = 'sold' where id = (select unit2 from ids);
select lives_ok(
  $$ insert into public.serial_units (org_id, variant_id, location_id, imei1, condition)
     select ids.org, iphone128, tsum, su.imei1, 'used'
     from ids join public.serial_units su on su.id = ids.unit2 $$,
  'проданный телефон можно принять снова (trade-in) с тем же IMEI'
);

-- ---------------------------------------------------------------- Остатки

select is(
  (select qty from public.stock_balances sb, ids
   where sb.location_id = ids.tsum and sb.variant_id = ids.iphone128),
  2, 'остаток iPhone 128 в ЦУМе посчитан из движений сида'
);

insert into public.stock_movements (org_id, location_id, variant_id, qty, movement_type, doc_type, doc_id)
select org, tsum, case_variant, -3, 'sale', 'sale', gen_random_uuid() from ids;
select is(
  (select qty from public.stock_balances sb, ids
   where sb.location_id = ids.tsum and sb.variant_id = ids.case_variant),
  22, 'движение -3 уменьшило остаток чехлов с 25 до 22'
);

create temp table balances_before as
  select location_id, variant_id, qty from public.stock_balances;
select private.rebuild_stock_balances((select org from ids));
select set_eq(
  'select location_id, variant_id, qty from public.stock_balances',
  'select location_id, variant_id, qty from balances_before',
  'полный пересчёт из движений совпадает с кэшем'
);

select throws_ok(
  $$ update public.stock_movements set qty = 100 $$,
  '42501', null, 'движение нельзя изменить'
);
select throws_ok(
  $$ delete from public.stock_movements $$,
  '42501', null, 'движение нельзя удалить'
);

-- ---------------------------------------------------------------- Чеки

insert into public.sales (id, org_id, location_id, status, subtotal_minor, total_minor)
select 'b0000000-0000-0000-0000-000000000001', org, tsum, 'completed', 6799000, 6799000
from ids;

select throws_ok(
  $$ insert into public.sale_lines (org_id, sale_id, variant_id, qty, unit_price_minor, total_minor)
     select org, 'b0000000-0000-0000-0000-000000000001', iphone128, 1, 6799000, 6799000 from ids $$,
  '23514', null, 'продажа серийного товара без serial_unit_id — отказ'
);

select throws_ok(
  $$ insert into public.sale_lines (org_id, sale_id, variant_id, serial_unit_id, qty,
                                    unit_price_minor, total_minor)
     select org, 'b0000000-0000-0000-0000-000000000001', iphone256, unit1, 1, 6799000, 6799000
     from ids $$,
  '23514', null, 'единица другого варианта — отказ'
);

select throws_ok(
  $$ insert into public.sale_lines (org_id, sale_id, variant_id, serial_unit_id, qty,
                                    unit_price_minor, total_minor)
     select org, 'b0000000-0000-0000-0000-000000000001', iphone128, unit1, 1, 6799000, 1
     from ids $$,
  '23514', null, 'итог строки не равен цена × кол-во − скидка — отказ'
);

insert into public.sale_lines (id, org_id, sale_id, variant_id, serial_unit_id, qty,
                               unit_price_minor, total_minor)
select 'c0000000-0000-0000-0000-000000000001', org, 'b0000000-0000-0000-0000-000000000001',
       iphone128, unit1, 1, 6799000, 6799000
from ids;

select results_eq(
  $$ select unit_cost_minor, currency, source from public.sale_line_costs
     where id = 'c0000000-0000-0000-0000-000000000001' $$,
  $$ values (6296400::bigint, 'KGS'::text, 'serial'::text) $$,
  'себестоимость серийной единицы зафиксирована в чеке сервером, в сомах по курсу партии'
);

insert into public.sales (id, org_id, location_id, status, subtotal_minor, total_minor)
select 'b0000000-0000-0000-0000-000000000002', org, tsum, 'completed', 180000, 180000 from ids;
insert into public.sale_lines (id, org_id, sale_id, variant_id, qty, unit_price_minor, total_minor)
select 'c0000000-0000-0000-0000-000000000002', org, 'b0000000-0000-0000-0000-000000000002',
       case_variant, 2, 90000, 180000
from ids;
select results_eq(
  $$ select unit_cost_minor, source from public.sale_line_costs
     where id = 'c0000000-0000-0000-0000-000000000002' $$,
  $$ values (30000::bigint, 'average'::text) $$,
  'себестоимость штучного товара — средняя по варианту'
);

-- Тот же телефон продан на втором устройстве офлайн.
insert into public.sales (id, org_id, location_id, status, subtotal_minor, total_minor)
select 'b0000000-0000-0000-0000-000000000003', org, tsum, 'completed', 6799000, 6799000 from ids;
select lives_ok(
  $$ insert into public.sale_lines (org_id, sale_id, variant_id, serial_unit_id, qty,
                                    unit_price_minor, total_minor)
     select org, 'b0000000-0000-0000-0000-000000000003', iphone128, unit1, 1, 6799000, 6799000
     from ids $$,
  'вторая продажа того же IMEI сохраняется, деньги не теряются'
);
select is(
  (select count(*)::int from public.alerts, ids
   where kind = 'serial_sold_twice' and entity_id = ids.unit1),
  1, 'и создаёт тревогу владельцу'
);

insert into public.sales (id, org_id, location_id, status, subtotal_minor, discount_minor, total_minor)
select 'b0000000-0000-0000-0000-000000000004', org, tsum, 'completed', 90000, 60000, 30000 from ids;
insert into public.sale_lines (org_id, sale_id, variant_id, qty, unit_price_minor,
                               discount_minor, total_minor)
select org, 'b0000000-0000-0000-0000-000000000004', case_variant, 1, 90000, 60000, 30000 from ids;
select is(
  (select count(*)::int from public.alerts where kind = 'price_below_min'),
  1, 'цена ниже минимальной — тревога'
);

insert into public.payments (org_id, sale_id, method, amount_minor)
select org, 'b0000000-0000-0000-0000-000000000002', 'cash', 180000 from ids;
update public.sales set status = 'cancelled', cancelled_at = now(), cancel_reason = 'тест'
where id = 'b0000000-0000-0000-0000-000000000002';
select is(
  (select count(*)::int from public.alerts where kind = 'sale_cancelled_after_payment'),
  1, 'отмена оплаченного чека — тревога'
);

select throws_ok(
  $$ delete from public.sales where id = 'b0000000-0000-0000-0000-000000000002' $$,
  '42501', null, 'чек нельзя удалить, даже отменённый'
);

select throws_ok(
  $$ insert into public.payments (org_id, sale_id, method, amount_minor, currency)
     select org, 'b0000000-0000-0000-0000-000000000001', 'cash', 100, 'EUR' from ids $$,
  '23514', null, 'неизвестная валюта — отказ'
);

-- ---------------------------------------------------------------- Изоляция организаций

insert into public.organizations (id, name) values
  ('20000000-0000-0000-0000-0000000000ff', 'Другая организация');
insert into public.locations (id, org_id, name) values
  ('30000000-0000-0000-0000-0000000000ff', '20000000-0000-0000-0000-0000000000ff', 'Точка');
select throws_ok(
  $$ insert into public.serial_units (org_id, variant_id, location_id, serial_number)
     select '20000000-0000-0000-0000-0000000000ff', iphone128,
            '30000000-0000-0000-0000-0000000000ff', 'X1'
     from ids $$,
  '23503', null, 'строка не может сослаться на товар чужой организации'
);

-- ---------------------------------------------------------------- Trade-in

insert into public.serial_units (id, org_id, variant_id, location_id, imei1, condition)
select 'd0000000-0000-0000-0000-000000000001', org, iphone128, tsum, '490154203237518', 'used'
from ids;
insert into public.trade_ins (org_id, location_id, variant_id, serial_unit_id, imei,
                              valuation_minor)
select org, tsum, iphone128, 'd0000000-0000-0000-0000-000000000001', '490154203237518', 4000000
from ids;
select results_eq(
  $$ select cost_minor, currency from public.serial_unit_costs
     where id = 'd0000000-0000-0000-0000-000000000001' $$,
  $$ values (4000000::bigint, 'KGS'::text) $$,
  'принятый в trade-in телефон получает себестоимость = оценке'
);

-- ---------------------------------------------------------------- Журнал

select ok(
  exists (
    select 1 from public.audit_log
    where entity = 'sales' and action = 'update'
      and entity_id = 'b0000000-0000-0000-0000-000000000002'
      and before ->> 'status' = 'completed' and after ->> 'status' = 'cancelled'
  ),
  'журнал хранит до и после изменения чека'
);
select throws_ok(
  $$ update public.audit_log set action = 'x' $$,
  '42501', null, 'журнал нельзя изменить'
);

select * from finish();
rollback;
