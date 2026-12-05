-- Перемещение, списание, ревизия.
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

-- Продавец 002 (ЦУМ) отправляет телефон и 3 чехла в Old Bishkek.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';

select is(
  public.post_transfer('{
    "id": "b1000000-0000-0000-0000-000000000001",
    "from_location_id": "30000000-0000-0000-0000-000000000001",
    "to_location_id": "30000000-0000-0000-0000-000000000002",
    "lines": [
      {"id": "b1100000-0000-0000-0000-000000000001",
       "variant_id": "70000000-0000-0000-0000-000000000001",
       "serial_unit_id": "80000000-0000-0000-0000-000000000002", "qty": 1},
      {"id": "b1100000-0000-0000-0000-000000000002",
       "variant_id": "70000000-0000-0000-0000-000000000004", "qty": 3}
    ]}'),
  'b1000000-0000-0000-0000-000000000001'::uuid, 'перемещение отправлено'
);
select is(
  (select status from public.serial_units
   where id = '80000000-0000-0000-0000-000000000002'),
  'in_transfer', 'телефон в пути'
);
select is(
  (select qty from public.stock_balances
   where location_id = '30000000-0000-0000-0000-000000000001'
     and variant_id = '70000000-0000-0000-0000-000000000004'),
  22, 'чехлы ушли из ЦУМа'
);
select throws_ok(
  $$ select public.post_transfer('{
    "id": "b1000000-0000-0000-0000-000000000002",
    "from_location_id": "30000000-0000-0000-0000-000000000001",
    "to_location_id": "30000000-0000-0000-0000-000000000002",
    "lines": [{"id": "b1100000-0000-0000-0000-000000000003",
       "variant_id": "70000000-0000-0000-0000-000000000001",
       "serial_unit_id": "80000000-0000-0000-0000-000000000002", "qty": 1}]}') $$,
  'P0001', 'unit_not_available', 'телефон в пути второй раз не отправить'
);
select throws_ok(
  $$ select public.post_transfer_receive('{"id": "b1000000-0000-0000-0000-000000000001"}') $$,
  '42501', null, 'продавец ЦУМа не принимает в чужой точке'
);
select throws_ok(
  $$ select public.post_write_off('{
    "id": "b2000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001", "reason": "damaged",
    "lines": [{"id": "b2100000-0000-0000-0000-000000000001",
       "variant_id": "70000000-0000-0000-0000-000000000004", "qty": 1}]}') $$,
  '42501', null, 'продавец не списывает'
);

-- Владелец принимает, списывает и проводит ревизию.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

select public.post_transfer_receive('{"id": "b1000000-0000-0000-0000-000000000001"}');
select is(
  (select location_id || ' ' || status from public.serial_units
   where id = '80000000-0000-0000-0000-000000000002'),
  '30000000-0000-0000-0000-000000000002 in_stock', 'телефон принят в Old Bishkek'
);
select is(
  public.post_transfer_receive('{"id": "b1000000-0000-0000-0000-000000000001"}'),
  'b1000000-0000-0000-0000-000000000001'::uuid, 'повторная приёмка ничего не меняет'
);
select is(
  (select qty from public.stock_balances
   where location_id = '30000000-0000-0000-0000-000000000002'
     and variant_id = '70000000-0000-0000-0000-000000000004'),
  3, 'чехлы пришли'
);

select public.post_write_off('{
  "id": "b2000000-0000-0000-0000-000000000002",
  "location_id": "30000000-0000-0000-0000-000000000001", "reason": "damaged",
  "lines": [{"id": "b2100000-0000-0000-0000-000000000002",
     "variant_id": "70000000-0000-0000-0000-000000000001",
     "serial_unit_id": "80000000-0000-0000-0000-000000000001", "qty": 1}]}');
select is(
  (select status from public.serial_units
   where id = '80000000-0000-0000-0000-000000000001'),
  'written_off', 'разбитый телефон списан'
);

-- Ревизия ЦУМа: чехлов 20 вместо 22, телефона 80..03 нет на полке.
select is(
  public.post_inventory('{
    "id": "b3000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001",
    "lines": [
      {"id": "b3100000-0000-0000-0000-000000000001",
       "variant_id": "70000000-0000-0000-0000-000000000004",
       "expected_qty": 22, "counted_qty": 20},
      {"id": "b3100000-0000-0000-0000-000000000002",
       "variant_id": "70000000-0000-0000-0000-000000000002",
       "serial_unit_id": "80000000-0000-0000-0000-000000000003",
       "expected_qty": 1, "counted_qty": 0}
    ]}') > 180000,
  true, 'недостача в сомах: два чехла и телефон'
);
select is(
  (select qty from public.stock_balances
   where location_id = '30000000-0000-0000-0000-000000000001'
     and variant_id = '70000000-0000-0000-0000-000000000004'),
  20, 'остаток выровнен по факту'
);
select is(
  (select (payload ->> 'qty')::int from public.alerts
   where kind = 'inventory_shortage'
     and entity_id = 'b3000000-0000-0000-0000-000000000001'),
  3, 'владелец получил тревогу о недостаче'
);

select * from finish();
rollback;
