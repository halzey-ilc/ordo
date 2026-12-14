-- Торг в две стороны: просьба покупателя и ответ магазина.
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.market_save_settings('{"org_id": "20000000-0000-0000-0000-000000000001",
  "showcase_enabled": true, "agent_enabled": true, "min_margin_pct": 0,
  "max_discount_minor": 200000}');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select public.torg_create_request('{"id": "b3000000-0000-0000-0000-000000000001",
  "text": "iPhone 15 128", "kind": "buy", "model": "iPhone 15 128"}');
create temp table mine as
  select * from public.torg_offers('b3000000-0000-0000-0000-000000000001')
  where org_id = '20000000-0000-0000-0000-000000000001';
select is((select count(*)::integer from mine), 1, 'магазин ответил');
select ok((select list_price_minor > price_minor from mine),
  'видна цена ценника: ясно, сколько сторговали');

select throws_ok(
  format($$select public.torg_ask_price('{"offer_id": "%s", "price_minor": %s}')$$,
    (select id from mine), (select price_minor + 100 from mine)),
  'P0001', 'invalid_price', 'просить дороже нельзя');
select lives_ok(
  format($$select public.torg_ask_price('{"offer_id": "%s", "price_minor": 6500000}')$$,
    (select id from mine)), 'покупатель просит 65 000');
select is((select status from public.torg_offers('b3000000-0000-0000-0000-000000000001')
  where id = (select id from mine)), 'countered', 'просьба видна покупателю');

-- Чужой человек просить не может.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  format($$select public.torg_ask_price('{"offer_id": "%s", "price_minor": 100}')$$,
    (select id from mine)), 'P0001', 'offer_not_found', 'чужой торг закрыт');

select is(
  (select buyer_price_minor from public.torg_open_requests('20000000-0000-0000-0000-000000000001')
   where id = 'b3000000-0000-0000-0000-000000000001'),
  6500000::bigint, 'продавец видит просьбу');
select throws_ok(
  $$select public.torg_make_offer('{"request_id": "b3000000-0000-0000-0000-000000000001",
    "org_id": "20000000-0000-0000-0000-000000000001", "price_minor": 6000000}')$$,
  'P0001', 'below_min_price', 'продавец не уступит ниже минимума, даже без товара в ответе');
select lives_ok(
  $$select public.torg_make_offer('{"request_id": "b3000000-0000-0000-0000-000000000001",
    "org_id": "20000000-0000-0000-0000-000000000001", "price_minor": 6500000}')$$,
  'продавец согласился');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select results_eq(
  $$select price_minor, status, buyer_price_minor
    from public.torg_offers('b3000000-0000-0000-0000-000000000001')
    where org_id = '20000000-0000-0000-0000-000000000001'$$,
  $$values (6500000::bigint, 'offered'::text, null::bigint)$$,
  'новая цена у покупателя, просьба снята');

-- Предел просьб.
do $$
declare i integer;
begin
  for i in 1..4 loop
    perform public.torg_ask_price(jsonb_build_object(
      'offer_id', (select id from mine), 'price_minor', 6400000 - i * 10000));
  end loop;
end $$;
select throws_ok(
  format($$select public.torg_ask_price('{"offer_id": "%s", "price_minor": 6000000}')$$,
    (select id from mine)), 'P0001', 'too_many_asks', 'не больше пяти просьб');

select lives_ok(
  format($$select public.market_place_order(jsonb_build_object(
    'id', 'b3000000-0000-0000-0000-0000000000aa', 'variant_id', '%s',
    'location_id', '%s', 'offer_id', '%s'))$$,
    (select variant_id from mine), (select location_id from mine),
    (select id from mine)),
  'цена магазина в силе и пока просьба ждёт ответа');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is(
  (select my_status from public.torg_open_requests('20000000-0000-0000-0000-000000000001')
   where id = 'b3000000-0000-0000-0000-000000000001'),
  'accepted', 'магазин видит, что сделка состоялась');

select * from finish();
rollback;
