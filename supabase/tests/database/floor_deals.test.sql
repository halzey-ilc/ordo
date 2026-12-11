-- Группа этажа (F-22): карточка товара и сделка между двумя магазинами.
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

-- Второй магазин: пользователь 003 — его владелец.
insert into public.organizations (id, name) values
  ('20000000-0000-0000-0000-000000000002', 'iStore (тест)');
insert into public.locations (id, org_id, name) values
  ('30000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000002',
   'ЦУМ, бутик 314');
insert into public.memberships (org_id, user_id, role) values
  ('20000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000003',
   'owner');

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

create temp table floor as
select public.chat_floor_create('{"id": "f1000000-0000-0000-0000-000000000001",
  "title": "3 этаж ЦУМ"}') as code;
grant select on floor to authenticated;
select is(
  public.chat_floor_create('{"id": "f1000000-0000-0000-0000-000000000001",
    "title": "3 этаж ЦУМ"}'),
  (select code from floor), 'повтор создания возвращает тот же код'
);

select public.chat_offer_post('{"id": "a1000000-0000-0000-0000-000000000001",
  "chat_id": "f1000000-0000-0000-0000-000000000001",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "variant_id": "70000000-0000-0000-0000-000000000001",
  "qty": 2, "price_minor": 9100000}');
select is(
  (select qty_left from public.chat_offers where id = 'a1000000-0000-0000-0000-000000000001'),
  2, 'карточка товара в группе'
);
select throws_ok(
  $$select public.chat_offer_post('{"id": "a1000000-0000-0000-0000-000000000002",
    "chat_id": "f1000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001",
    "variant_id": "70000000-0000-0000-0000-000000000001",
    "qty": 50, "price_minor": 9100000}')$$,
  'P0001', 'offer_not_in_stock', 'больше, чем на складе, не предложить'
);
select throws_ok(
  $$select public.chat_offer_take('{"id": "b1000000-0000-0000-0000-000000000009",
    "offer_id": "a1000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001", "qty": 1}')$$,
  'P0001', 'offer_own_shop', 'у своего магазина не забрать'
);

-- Владелец второго магазина входит по коду и забирает телефон.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';

select throws_ok(
  $$select public.chat_offer_take('{"id": "b1000000-0000-0000-0000-000000000001",
    "offer_id": "a1000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000003", "qty": 1}')$$,
  '42501', null, 'не участник группы не забирает'
);
select isnt(
  public.chat_floor_join(jsonb_build_object('code', lower((select code from floor)))),
  null, 'вход в группу по коду'
);
select is(
  (select display_name from public.chat_members
   where user_id = '10000000-0000-0000-0000-000000000003'
     and chat_id = 'f1000000-0000-0000-0000-000000000001'),
  'Чужой пользователь (демо) · iStore (тест)', 'в группе видно, из какого магазина'
);
select throws_ok(
  $$select public.chat_offer_take('{"id": "b1000000-0000-0000-0000-000000000001",
    "offer_id": "a1000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000003", "qty": 5}')$$,
  'P0001', 'offer_not_enough', 'больше карточки не забрать'
);
select public.chat_offer_take('{"id": "b1000000-0000-0000-0000-000000000001",
  "offer_id": "a1000000-0000-0000-0000-000000000001",
  "location_id": "30000000-0000-0000-0000-000000000003", "qty": 1}');
select public.chat_offer_take('{"id": "b1000000-0000-0000-0000-000000000001",
  "offer_id": "a1000000-0000-0000-0000-000000000001",
  "location_id": "30000000-0000-0000-0000-000000000003", "qty": 1}');
select is(
  (select count(*)::integer from public.interstore_deals),
  1, 'повтор «Забрать» не создаёт вторую сделку'
);
select is(
  (select array_agg(kind order by created_at) from public.chat_messages
   where chat_id = 'f1000000-0000-0000-0000-000000000001'),
  array['offer', 'deal'], 'в переписке карточка и сделка'
);

reset role;

select is(
  (select qty_left from public.chat_offers where id = 'a1000000-0000-0000-0000-000000000001'),
  1, 'в карточке осталась одна штука'
);
select is(
  (select coalesce(sum(qty), 0)::integer from public.stock_balances
   where org_id = '20000000-0000-0000-0000-000000000002'),
  1, 'телефон на складе покупателя'
);
select is(
  (select count(*)::integer from public.serial_units su
   join public.serial_units src on src.imei1 = su.imei1
   where su.org_id = '20000000-0000-0000-0000-000000000002'
     and su.status = 'in_stock' and src.status = 'sold'
     and src.org_id = '20000000-0000-0000-0000-000000000001'),
  1, 'у продавца продан тот же IMEI, что пришёл покупателю'
);
select is(
  (select c.unit_cost_minor from public.receipt_line_costs c
   where c.org_id = '20000000-0000-0000-0000-000000000002'),
  9100000::bigint, 'себестоимость у покупателя — цена сделки'
);
select is(
  (select s.total_minor from public.sales s
   join public.interstore_deals d on d.sale_id = s.id),
  9100000::bigint, 'продажа у продавца на сумму сделки'
);
select is(
  (select c.linked_org_id from public.debts db
   join public.contacts c on c.id = db.contact_id
   join public.interstore_deals d on d.debt_id = db.id),
  '20000000-0000-0000-0000-000000000002'::uuid,
  'долг записан на карточку магазина-покупателя'
);

-- Продавец получает деньги в «Деньгах»: сделка закрывается у обоих.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is(
  (select count(*)::integer from public.chat_offers),
  0, 'не участник группы карточек не видит'
);
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.pay_debt(jsonb_build_object(
  'id', 'e1000000-0000-0000-0000-000000000001',
  'debt_id', (select debt_id from public.interstore_deals),
  'method', 'cash', 'amount_minor', 9100000));
select is(
  (select status from public.interstore_deals),
  'paid', 'оплата долга закрыла сделку'
);

select * from finish();
rollback;
