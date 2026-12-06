-- Закупка в долларах: курс партии и себестоимость в сомах для прибыли.
begin;
create extension if not exists pgtap with schema extensions;
select plan(5);

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

-- Владелец принимает телефон за $500 по курсу 90.
select public.post_receipt('{
  "id": "ab000000-0000-0000-0000-000000000031",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "currency": "USD", "fx_rate_micros": 90000000,
  "lines": [{"id": "a1000000-0000-0000-0000-000000000031",
             "variant_id": "70000000-0000-0000-0000-000000000001",
             "unit_cost_minor": 50000,
             "serial": {"id": "b0000000-0000-0000-0000-000000000031",
                        "imei1": "490154203237518"}}]
}');

select is(
  (select cost_minor || ' ' || currency || ' ' || fx_rate_micros
   from public.serial_unit_costs where id = 'b0000000-0000-0000-0000-000000000031'),
  '50000 USD 90000000', 'закупка хранится в долларах с курсом партии'
);
select is(
  private.latest_rate('20000000-0000-0000-0000-000000000001', 'USD', 'KGS'),
  90000000::bigint, 'курс партии стал курсом организации'
);

select public.post_sale('{
  "id": "c0000000-0000-0000-0000-000000000031",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "lines": [
    {"id": "c1000000-0000-0000-0000-000000000031",
     "variant_id": "70000000-0000-0000-0000-000000000001",
     "serial_unit_id": "b0000000-0000-0000-0000-000000000031",
     "qty": 1, "unit_price_minor": 5000000},
    {"id": "c1000000-0000-0000-0000-000000000032",
     "variant_id": "70000000-0000-0000-0000-000000000001",
     "serial_unit_id": "80000000-0000-0000-0000-000000000001",
     "qty": 1, "unit_price_minor": 7000000},
    {"id": "c1000000-0000-0000-0000-000000000033",
     "variant_id": "70000000-0000-0000-0000-000000000004",
     "qty": 1, "unit_price_minor": 90000}
  ],
  "payments": [{"id": "f0000000-0000-0000-0000-000000000031", "method": "cash", "amount_minor": 12090000}]}');

select is(
  (select unit_cost_minor || ' ' || currency from public.sale_line_costs
   where id = 'c1000000-0000-0000-0000-000000000031'),
  '4500000 KGS', '$500 × 90 = 45 000 сом'
);
select is(
  (select unit_cost_minor || ' ' || currency from public.sale_line_costs
   where id = 'c1000000-0000-0000-0000-000000000032'),
  '6296400 KGS', 'старая партия — по своему курсу 87,45, не по новому'
);
select is(
  (select unit_cost_minor || ' ' || currency from public.sale_line_costs
   where id = 'c1000000-0000-0000-0000-000000000033'),
  '30000 KGS', 'сомовая себестоимость не меняется'
);

select * from finish();
rollback;
