-- Ordo Market, Торг, паспорт вещи.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

-- Покупатель — 003: без магазина. Продавец — 002, владелец — 001.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';

select ok(
  (select count(*) from public.market_search('iphone 15')) > 0,
  'покупатель видит телефоны на витрине'
);
select is(
  (select count(*)::integer from public.market_search('xiaomi redmi')),
  0,
  'чего нет в наличии, того нет на витрине'
);

select is(
  public.torg_create_request('{
    "id": "ac000000-0000-0000-0000-000000000001",
    "text": "iPhone 15, до 66 тысяч", "kind": "buy",
    "model": "iPhone 15", "budget_minor": 6600000
  }'),
  'ac000000-0000-0000-0000-000000000001'::uuid,
  'запрос в торг создан'
);
select is(
  (select price_minor from public.torg_offers('ac000000-0000-0000-0000-000000000001')),
  6620000::bigint,
  'агент не опускается ниже закупки с маржой 5% (0021_agent_rules.sql)'
);
select is(
  (select perk from public.torg_offers('ac000000-0000-0000-0000-000000000001')),
  'Чехол в подарок',
  'агент добавил подарок'
);

create temp table placed as
select * from public.market_place_order(jsonb_build_object(
  'id', 'ad000000-0000-0000-0000-000000000001',
  'variant_id', (select variant_id from public.torg_offers('ac000000-0000-0000-0000-000000000001')),
  'location_id', (select location_id from public.torg_offers('ac000000-0000-0000-0000-000000000001')),
  'offer_id', (select id from public.torg_offers('ac000000-0000-0000-0000-000000000001'))
));
select is(
  (select total_minor from placed), 6620000::bigint,
  'бронь по цене из торга'
);
select is(
  (select count(*)::integer from public.market_my_orders()), 1,
  'бронь в покупках'
);
select is(
  (select count(*)::integer from public.online_orders), 0,
  'таблицы закрыты: только через функции'
);
select throws_ok(
  $$ select * from public.market_shop_orders('20000000-0000-0000-0000-000000000001') $$,
  '42501', null, 'покупатель не видит брони магазина'
);

-- Продавец магазина.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is(
  (select count(*)::integer
   from public.market_shop_orders('20000000-0000-0000-0000-000000000001')),
  1, 'продавец видит бронь'
);
select lives_ok(
  $$ select public.market_set_order_status('ad000000-0000-0000-0000-000000000001', 'ready') $$,
  'продавец отметил «собрали»'
);
select throws_ok(
  $$ select * from public.torg_offers('ac000000-0000-0000-0000-000000000001') $$,
  'P0001', 'request_not_found', 'чужой запрос не виден'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select public.torg_create_request('{
  "id": "ac000000-0000-0000-0000-000000000002",
  "text": "Galaxy A55", "kind": "buy", "model": "Galaxy A55"
}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$ select public.torg_make_offer('{
       "request_id": "ac000000-0000-0000-0000-000000000002",
       "org_id": "20000000-0000-0000-0000-000000000001",
       "variant_id": "70000000-0000-0000-0000-000000000003",
       "price_minor": 3000000}') $$,
  'P0001', 'below_min_price', 'продавцу нельзя ниже минимальной цены'
);
select throws_ok(
  $$ select public.market_save_settings('{
       "org_id": "20000000-0000-0000-0000-000000000001",
       "showcase_enabled": false}') $$,
  '42501', null, 'витрину настраивает только владелец'
);

-- Паспорт вещи.
reset role;
create temp table seeded as
select imei1 from public.serial_units
where id = '80000000-0000-0000-0000-000000000001';
grant all on seeded to authenticated;
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select is(
  (select public.item_passport(imei1) ->> 'product_name' from seeded),
  'iPhone 15', 'паспорт по IMEI'
);
select throws_ok(
  $$ select public.item_passport('123') $$,
  'P0001', 'invalid_imei', 'неверный IMEI'
);

select * from finish();
rollback;
