-- Смены, возвраты, расходы.
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

-- Продавец 002 работает в ЦУМе (точка 30..01).
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';

select is(
  public.post_shift_open('{"id": "af000000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001",
    "opening_cash_minor": 500000}'),
  'af000000-0000-0000-0000-000000000001'::uuid, 'смена открыта'
);

-- Продажа двух чехлов в смене: 1 800 сом наличными.
select public.post_sale('{
  "id": "af100000-0000-0000-0000-000000000001",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "shift_id": "af000000-0000-0000-0000-000000000001",
  "lines": [{"id": "af110000-0000-0000-0000-000000000001",
             "variant_id": "70000000-0000-0000-0000-000000000004",
             "qty": 2, "unit_price_minor": 90000}],
  "payments": [{"id": "af120000-0000-0000-0000-000000000001",
                "method": "cash", "amount_minor": 180000}]
}');

-- Возврат одного чехла наличными.
select is(
  public.post_refund('{
    "id": "af200000-0000-0000-0000-000000000001",
    "sale_id": "af100000-0000-0000-0000-000000000001",
    "shift_id": "af000000-0000-0000-0000-000000000001",
    "method": "cash", "reason": "не подошёл",
    "lines": [{"id": "af210000-0000-0000-0000-000000000001",
               "sale_line_id": "af110000-0000-0000-0000-000000000001",
               "qty": 1}]
  }'),
  90000::bigint, 'возврат половины строки — половина суммы'
);
select is(
  public.post_refund('{
    "id": "af200000-0000-0000-0000-000000000001",
    "sale_id": "af100000-0000-0000-0000-000000000001",
    "method": "cash",
    "lines": [{"id": "af210000-0000-0000-0000-000000000001",
               "sale_line_id": "af110000-0000-0000-0000-000000000001",
               "qty": 1}]
  }'),
  90000::bigint, 'повтор возврата ничего не меняет'
);
select throws_ok(
  $$ select public.post_refund('{
    "id": "af200000-0000-0000-0000-000000000002",
    "sale_id": "af100000-0000-0000-0000-000000000001",
    "method": "cash",
    "lines": [{"id": "af210000-0000-0000-0000-000000000002",
               "sale_line_id": "af110000-0000-0000-0000-000000000001",
               "qty": 2}]}') $$,
  'P0001', 'refund_too_many', 'нельзя вернуть больше, чем продали'
);

-- Такси из кассы: 200 сом.
select is(
  public.post_expense('{"id": "af300000-0000-0000-0000-000000000001",
    "location_id": "30000000-0000-0000-0000-000000000001",
    "shift_id": "af000000-0000-0000-0000-000000000001",
    "category": "taxi", "amount_minor": 20000}'),
  'af300000-0000-0000-0000-000000000001'::uuid, 'расход записан'
);
select throws_ok(
  $$ select public.post_expense('{"id": "af300000-0000-0000-0000-000000000002",
    "location_id": "30000000-0000-0000-0000-000000000002",
    "category": "taxi", "amount_minor": 20000}') $$,
  '42501', null, 'расход только в своей точке'
);

-- Ожидается: 5 000 + 1 800 − 900 − 200 = 5 700 сом. Насчитали 5 600.
select is(
  public.post_shift_close('{"id": "af000000-0000-0000-0000-000000000001",
    "counted_cash_minor": 560000, "reason": "expense", "note": " такси "}'),
  570000::bigint, 'сервер сам посчитал ожидаемые наличные'
);
select is(
  public.post_shift_close('{"id": "af000000-0000-0000-0000-000000000001",
    "counted_cash_minor": 1}'),
  570000::bigint, 'закрытую смену второй раз не закрыть'
);

reset role;
select is(
  (select status from public.shifts where id = 'af000000-0000-0000-0000-000000000001'),
  'closed', 'смена закрыта'
);
select is(
  (select count(*)::integer from public.alerts
   where kind = 'cash_mismatch'
     and entity_id = 'af000000-0000-0000-0000-000000000001'),
  1, 'расхождение — тревога владельцу'
);
select is(
  (select payload ->> 'reason' from public.alerts
   where kind = 'cash_mismatch'
     and entity_id = 'af000000-0000-0000-0000-000000000001'),
  'expense', 'причина расхождения в тревоге'
);
select is(
  (select close_note from public.shifts
   where id = 'af000000-0000-0000-0000-000000000001'),
  'такси', 'комментарий к закрытию без пробелов по краям'
);
select is(
  (select sum(qty)::integer from public.stock_movements
   where doc_id = 'af200000-0000-0000-0000-000000000001'),
  1, 'возвращённый чехол вернулся на склад'
);

select * from finish();
rollback;
