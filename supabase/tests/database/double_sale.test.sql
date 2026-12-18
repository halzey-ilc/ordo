-- Один телефон продан офлайн на двух устройствах (ТЗ, «Синхронизация»).
-- Путь целиком, как его проходит приложение: два документа post_sale от
-- разных людей, повтор второго после обрыва связи. Деньги не теряются,
-- тревога одна, разбирает владелец.
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

-- Продавец на кассе ЦУМа продаёт iPhone 80..02.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select lives_ok($$ select public.post_sale('{
  "id": "c5000000-0000-0000-0000-000000000001",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "lines": [{"id": "c5100000-0000-0000-0000-000000000001",
             "variant_id": "70000000-0000-0000-0000-000000000001",
             "serial_unit_id": "80000000-0000-0000-0000-000000000002",
             "qty": 1, "unit_price_minor": 6799000}],
  "payments": [{"id": "c5200000-0000-0000-0000-000000000001",
                "method": "cash", "amount_minor": 6799000}]
}') $$, 'первое устройство: продавец продал телефон');

-- Владелец без сети продал тот же телефон со своего телефона.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
create temp table second_sale (doc jsonb);
insert into second_sale values ('{
  "id": "c5000000-0000-0000-0000-000000000002",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "lines": [{"id": "c5100000-0000-0000-0000-000000000002",
             "variant_id": "70000000-0000-0000-0000-000000000001",
             "serial_unit_id": "80000000-0000-0000-0000-000000000002",
             "qty": 1, "unit_price_minor": 6700000}],
  "payments": [{"id": "c5200000-0000-0000-0000-000000000002",
                "method": "mbank", "amount_minor": 6700000}]
}');
select lives_ok($$ select public.post_sale(doc) from second_sale $$,
  'второе устройство: продажа не отвергнута, очередь не встаёт');
-- Связь оборвалась до ответа: приложение отправляет документ ещё раз.
select lives_ok($$ select public.post_sale(doc) from second_sale $$,
  'повтор второго документа проходит');

reset role;
select is(
  (select count(*)::int from public.sales
   where id in ('c5000000-0000-0000-0000-000000000001',
                'c5000000-0000-0000-0000-000000000002')),
  2, 'обе продажи на сервере');
select is(
  (select sum(amount_minor)::bigint from public.payments
   where sale_id in ('c5000000-0000-0000-0000-000000000001',
                     'c5000000-0000-0000-0000-000000000002')),
  13499000::bigint, 'оба платежа учтены, повтор их не удвоил');
select is(
  (select count(*)::int from public.alerts
   where kind = 'serial_sold_twice'
     and entity_id = '80000000-0000-0000-0000-000000000002'),
  1, 'владельцу одна тревога, а не по одной на каждый повтор');
select is(
  (select status from public.serial_units
   where id = '80000000-0000-0000-0000-000000000002'),
  'sold', 'телефон числится проданным');
select is(
  (select count(*)::int from public.stock_movements
   where serial_unit_id = '80000000-0000-0000-0000-000000000002'
     and movement_type = 'sale'),
  2, 'оба списания видны в движениях: владелец сверит и поправит');

select * from finish();
rollback;
