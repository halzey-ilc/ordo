-- Правила агента Торга (F-10): маржа, скидка, порог «спрашивать меня».
begin;
create extension if not exists pgtap with schema extensions;
select plan(10);

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

-- iPhone 15 128: ценник 67 990, минимум 65 000, закупка $720 по 87,45.
select public.market_save_settings('{"org_id": "20000000-0000-0000-0000-000000000001",
  "showcase_enabled": true, "agent_enabled": true, "min_margin_pct": 5,
  "max_discount_minor": 200000}');
select is(
  (select price_minor from public.torg_agent_try(
    '20000000-0000-0000-0000-000000000001', 'iPhone 15 128')),
  6620000::bigint,
  'маржа 5% от закупки в долларах держит цену выше скидки'
);

select public.market_save_settings('{"org_id": "20000000-0000-0000-0000-000000000001",
  "showcase_enabled": true, "agent_enabled": true, "min_margin_pct": 0,
  "max_discount_minor": 200000}');
select is(
  (select price_minor from public.torg_agent_try(
    '20000000-0000-0000-0000-000000000001', 'iPhone 15 128')),
  6590000::bigint,
  'без маржи — ценник минус 2 000, вниз до 100 сом'
);

select public.market_save_settings('{"org_id": "20000000-0000-0000-0000-000000000001",
  "showcase_enabled": true, "agent_enabled": true, "min_margin_pct": 0,
  "max_discount_minor": 5000000}');
select is(
  (select price_minor from public.torg_agent_try(
    '20000000-0000-0000-0000-000000000001', 'iPhone 15 128')),
  6500000::bigint,
  'большая скидка не опускает ниже минимальной цены'
);

select public.market_save_settings('{"org_id": "20000000-0000-0000-0000-000000000001",
  "showcase_enabled": true, "agent_enabled": true, "min_margin_pct": 0,
  "max_discount_minor": 200000, "ask_from_minor": 6000000}');
select ok(
  (select needs_approval from public.torg_agent_try(
    '20000000-0000-0000-0000-000000000001', 'iPhone 15 128')),
  'дороже порога агент спрашивает владельца'
);

-- Покупатель просит цену.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select public.torg_create_request('{"id": "b2000000-0000-0000-0000-000000000001",
  "text": "iPhone 15 128", "kind": "buy", "model": "iPhone 15 128"}');
select public.torg_create_request('{"id": "b2000000-0000-0000-0000-000000000002",
  "text": "iPhone 15 128 ещё", "kind": "buy", "model": "iPhone 15 128"}');
select is(
  (select count(*)::integer from public.torg_offers('b2000000-0000-0000-0000-000000000001')),
  0, 'цену, которая ждёт одобрения, покупатель не видит'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is(
  (select my_status from public.torg_open_requests('20000000-0000-0000-0000-000000000001')
   where id = 'b2000000-0000-0000-0000-000000000001'),
  'suggested', 'владелец видит предложение агента'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$select public.torg_approve_offer('{"org_id": "20000000-0000-0000-0000-000000000001",
    "request_id": "b2000000-0000-0000-0000-000000000001"}')$$,
  '42501', null, 'продавец не одобряет цену выше порога'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.torg_approve_offer('{"org_id": "20000000-0000-0000-0000-000000000001",
  "request_id": "b2000000-0000-0000-0000-000000000001"}');
select public.torg_approve_offer('{"org_id": "20000000-0000-0000-0000-000000000001",
  "request_id": "b2000000-0000-0000-0000-000000000002"}');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select is(
  (select price_minor from public.torg_offers('b2000000-0000-0000-0000-000000000001')),
  6590000::bigint, 'после «Отдать за» покупатель видит цену'
);
select is(
  (select count(*)::integer from public.torg_offers('b2000000-0000-0000-0000-000000000001')),
  1, 'в запросе только его предложения, не чужих запросов'
);
select is(
  (select offers from public.torg_my_requests()
   where id = 'b2000000-0000-0000-0000-000000000001'),
  1, 'счётчик предложений у покупателя'
);

select * from finish();
rollback;
