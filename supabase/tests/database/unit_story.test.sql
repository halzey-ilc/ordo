-- Фото телефона, поставщик в приходе, история с людьми и бронью.
begin;
create extension if not exists pgtap with schema extensions;
select plan(10);

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';

select public.post_receipt('{
  "id": "ab000000-0000-0000-0000-0000000000f1",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "supplier": " Мобайл Опт ", "note": "0148",
  "lines": [{"id": "a1000000-0000-0000-0000-0000000000f1",
             "variant_id": "70000000-0000-0000-0000-000000000001",
             "serial": {"id": "80000000-0000-0000-0000-0000000000f1",
                        "imei1": "490154203237518"}}]
}');
select is(
  public.unit_story('80000000-0000-0000-0000-0000000000f1') #>> '{received,supplier}',
  'Мобайл Опт', 'в истории видно, от кого пришёл'
);
select is(
  public.unit_story('80000000-0000-0000-0000-0000000000f1') #>> '{received,note}',
  '0148', 'и номер накладной'
);
select public.post_receipt('{
  "id": "ab000000-0000-0000-0000-0000000000f2",
  "location_id": "30000000-0000-0000-0000-000000000001",
  "supplier": "мобайл опт",
  "lines": [{"id": "a1000000-0000-0000-0000-0000000000f2",
             "variant_id": "70000000-0000-0000-0000-000000000004", "qty": 1}]
}');
select is(
  (select count(*)::integer from public.contacts
   where kind = 'supplier' and lower(name) = 'мобайл опт'),
  1, 'второй приход не заводит поставщика заново'
);

select lives_ok(
  $$ select public.post_unit_photo('{"id": "d3000000-0000-0000-0000-000000000001",
    "serial_unit_id": "80000000-0000-0000-0000-0000000000f1", "is_box": true,
    "path": "20000000-0000-0000-0000-000000000001/80000000-0000-0000-0000-0000000000f1/a.jpg"}') $$,
  'продавец добавил фото телефона'
);
select throws_ok(
  $$ select public.post_unit_photo('{"id": "d3000000-0000-0000-0000-000000000002",
    "serial_unit_id": "80000000-0000-0000-0000-0000000000f1",
    "path": "99999999-0000-0000-0000-000000000001/x/a.jpg"}') $$,
  '23514', null, 'чужой путь не принимаем'
);
select throws_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('unit-photos', '99999999-0000-0000-0000-000000000001/p/a.jpg') $$,
  '42501', null, 'в папку чужой организации нельзя'
);

select is(
  public.unit_story('80000000-0000-0000-0000-0000000000f1') -> 'booking',
  'null'::jsonb, 'брони нет'
);
reset role;
insert into public.online_orders
  (id, org_id, buyer_id, variant_id, location_id, status, total_minor, currency, code)
values
  ('e1000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
   '10000000-0000-0000-0000-000000000003', '70000000-0000-0000-0000-000000000001',
   '30000000-0000-0000-0000-000000000001', 'new', 7490000, 'KGS', '0427');
set local role authenticated;
select is(
  (public.unit_story('80000000-0000-0000-0000-0000000000f1') #>> '{booking,exact}')::boolean,
  false, 'бронь на модель, а не на этот аппарат'
);

-- Посторонний.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select throws_ok(
  $$ select public.unit_story('80000000-0000-0000-0000-0000000000f1') $$,
  '42501', null, 'чужой телефон не показываем'
);
select is(
  (select count(*)::integer from public.unit_photos), 0, 'и фото тоже'
);

select * from finish();
rollback;
