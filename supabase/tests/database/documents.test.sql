-- Документы: post_receipt, post_sale, pay_debt.
begin;
create extension if not exists pgtap with schema extensions;
select plan(18);

-- Демо-магазин из seed: точка 1 — ЦУМ (у продавца), точка 2 — вторая.
-- Вариант 70..01 — iPhone 15 128 ГБ (серийный), 70..04 — чехол (штучный).

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';

-- Продавец принимает 5 чехлов и указывает закупку — она не сохранится.
select is(
  public.post_receipt('{
    "id": "ab000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001",
    "lines": [{"id": "a1000000-0000-0000-0000-000000000001",
               "variant_id": "70000000-0000-0000-0000-000000000004",
               "qty": 5, "unit_cost_minor": 40000}]
  }'),
  'ab000000-0000-0000-0000-000000000001'::uuid, 'продавец провёл приход'
);
reset role;
create temp table bal as
select qty from public.stock_balances
where location_id = '30000000-0000-0000-0000-000000000001'
  and variant_id = '70000000-0000-0000-0000-000000000004';
grant all on bal to authenticated;
select is(
  (select count(*)::integer from public.receipt_line_costs
   where id = 'a1000000-0000-0000-0000-000000000001'),
  0, 'закупку от продавца не записываем'
);
set local role authenticated;

-- Повтор того же документа ничего не меняет.
select public.post_receipt('{
  "id": "ab000000-0000-0000-0000-000000000001",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "lines": [{"id": "a1000000-0000-0000-0000-000000000001",
             "variant_id": "70000000-0000-0000-0000-000000000004", "qty": 5}]
}');
select is(
  (select qty from public.stock_balances
   where location_id = '30000000-0000-0000-0000-000000000001'
     and variant_id = '70000000-0000-0000-0000-000000000004'),
  (select qty from bal), 'повтор прихода не удваивает остаток'
);

select throws_ok(
  $$ select public.post_receipt('{
       "id": "ab000000-0000-0000-0000-000000000009",
       "location_id": "30000000-0000-0000-0000-000000000002",
       "lines": [{"id": "a1000000-0000-0000-0000-000000000009",
                  "variant_id": "70000000-0000-0000-0000-000000000004", "qty": 1}]
     }') $$,
  '42501', null, 'продавец не проводит приход в чужую точку'
);

-- Владелец принимает телефон по IMEI с закупкой.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.post_receipt('{
  "id": "ab000000-0000-0000-0000-000000000002",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "currency": "KGS",
  "lines": [{"id": "a1000000-0000-0000-0000-000000000002",
             "variant_id": "70000000-0000-0000-0000-000000000001",
             "unit_cost_minor": 6264000,
             "serial": {"id": "b0000000-0000-0000-0000-000000000001",
                        "imei1": "490154203237518", "battery_pct": 100}}]
}');
select is(
  (select status from public.serial_units
   where id = 'b0000000-0000-0000-0000-000000000001'),
  'in_stock', 'телефон на складе'
);
select is(
  (select cost_minor from public.serial_unit_costs
   where id = 'b0000000-0000-0000-0000-000000000001'),
  6264000::bigint, 'себестоимость единицы записана'
);
select throws_ok(
  $$ select public.post_receipt('{
       "id": "ab000000-0000-0000-0000-000000000003",
       "location_id": "30000000-0000-0000-0000-000000000001",
       "lines": [{"id": "a1000000-0000-0000-0000-000000000003",
                  "variant_id": "70000000-0000-0000-0000-000000000001",
                  "serial": {"id": "b0000000-0000-0000-0000-000000000002",
                             "imei1": "490154203237518"}}]
     }') $$,
  '23505', null, 'дубль IMEI на складе отклоняется целиком'
);

-- Продавец продаёт телефон и 2 чехла: часть наличными, часть в долг.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is(
  public.post_sale('{
    "id": "c0000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001",
    "customer": {"id": "d0000000-0000-0000-0000-000000000001",
                 "name": "Бакыт", "phone": "+996700000001"},
    "lines": [
      {"id": "c1000000-0000-0000-0000-000000000001",
       "variant_id": "70000000-0000-0000-0000-000000000001",
       "serial_unit_id": "b0000000-0000-0000-0000-000000000001",
       "qty": 1, "unit_price_minor": 6799000, "discount_minor": 99000},
      {"id": "c1000000-0000-0000-0000-000000000002",
       "variant_id": "70000000-0000-0000-0000-000000000004",
       "qty": 2, "unit_price_minor": 90000}
    ],
    "debt": {"id": "e0000000-0000-0000-0000-000000000001", "kind": "installment",
             "principal_minor": 3000000,
             "schedule": [
               {"seq": 1, "due_date": "2027-01-05", "amount_minor": 1500000},
               {"seq": 2, "due_date": "2027-02-05", "amount_minor": 1500000}]},
    "payments": [
      {"id": "f0000000-0000-0000-0000-000000000001", "method": "cash", "amount_minor": 3880000},
      {"id": "f0000000-0000-0000-0000-000000000002", "method": "debt", "amount_minor": 3000000}
    ]
  }'),
  'c0000000-0000-0000-0000-000000000001'::uuid, 'продажа проведена'
);
select is(
  (select total_minor from public.sales where id = 'c0000000-0000-0000-0000-000000000001'),
  6880000::bigint, 'итог чека — сумма строк после скидок'
);
select is(
  (select status from public.serial_units
   where id = 'b0000000-0000-0000-0000-000000000001'),
  'sold', 'телефон продан'
);
select is(
  (select qty from public.stock_balances
   where location_id = '30000000-0000-0000-0000-000000000001'
     and variant_id = '70000000-0000-0000-0000-000000000004'),
  (select qty - 2 from bal), 'чехлы списаны со склада'
);
select is(
  (select count(*)::integer from public.installment_schedule
   where debt_id = 'e0000000-0000-0000-0000-000000000001'),
  2, 'график рассрочки создан'
);

select throws_ok(
  $$ select public.post_sale('{
       "id": "c0000000-0000-0000-0000-000000000002",
       "location_id": "30000000-0000-0000-0000-000000000001",
       "lines": [{"id": "c1000000-0000-0000-0000-000000000003",
                  "variant_id": "70000000-0000-0000-0000-000000000004",
                  "qty": 1, "unit_price_minor": 90000}],
       "payments": [{"id": "f0000000-0000-0000-0000-000000000003",
                     "method": "cash", "amount_minor": 80000}]
     }') $$,
  'P0001', 'payments_mismatch', 'оплата не сходится с итогом — чек не принят'
);
select is(
  (select count(*)::integer from public.sales
   where id = 'c0000000-0000-0000-0000-000000000002'),
  0, 'от отклонённого чека ничего не осталось'
);

-- Оплаты долга: частичная гасит первый платёж графика, полная закрывает.
select public.pay_debt('{"id": "f1000000-0000-0000-0000-000000000001",
  "debt_id": "e0000000-0000-0000-0000-000000000001",
  "method": "cash", "amount_minor": 2000000}');
select is(
  (select array_agg(paid_minor order by seq) from public.installment_schedule
   where debt_id = 'e0000000-0000-0000-0000-000000000001'),
  array[1500000, 500000]::bigint[], 'платёж гасит график по порядку'
);
select is(
  (select status from public.debts where id = 'e0000000-0000-0000-0000-000000000001'),
  'open', 'долг ещё открыт'
);
-- Повтор платежа не считается дважды.
select public.pay_debt('{"id": "f1000000-0000-0000-0000-000000000001",
  "debt_id": "e0000000-0000-0000-0000-000000000001",
  "method": "cash", "amount_minor": 2000000}');
select public.pay_debt('{"id": "f1000000-0000-0000-0000-000000000002",
  "debt_id": "e0000000-0000-0000-0000-000000000001",
  "method": "mbank", "amount_minor": 1000000}');
select is(
  (select status from public.debts where id = 'e0000000-0000-0000-0000-000000000001'),
  'paid', 'долг закрыт'
);

-- Посторонний пользователь не проводит продажу.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select throws_ok(
  $$ select public.post_sale('{"id": "c0000000-0000-0000-0000-000000000009",
       "location_id": "30000000-0000-0000-0000-000000000001",
       "lines": [], "payments": []}') $$,
  '42501', null, 'посторонний не продаёт'
);

select * from finish();
rollback;
