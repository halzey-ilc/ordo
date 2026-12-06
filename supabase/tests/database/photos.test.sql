-- Фото товаров: кто может загружать, какой путь допустим.
begin;
create extension if not exists pgtap with schema extensions;
select plan(6);

set local role authenticated;

-- Владелец 001 загружает фото в папку своей организации.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select lives_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('product-photos',
       '20000000-0000-0000-0000-000000000001/60000000-0000-0000-0000-000000000001/a.jpg') $$,
  'владелец загружает фото своей организации'
);
select throws_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('product-photos', '99999999-0000-0000-0000-000000000001/p/a.jpg') $$,
  '42501', null, 'в папку чужой организации нельзя'
);
select throws_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('product-photos', 'not-a-uuid/a.jpg') $$,
  '42501', null, 'путь без организации не принимается'
);
select throws_ok(
  $$ update public.products
     set photo_path = '99999999-0000-0000-0000-000000000001/p/a.jpg'
     where id = '60000000-0000-0000-0000-000000000001' $$,
  '23514', null, 'в карточке товара — только путь своей организации'
);

-- Продавец 002 фото не загружает: каталог правят владелец и администратор.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$ insert into storage.objects (bucket_id, name)
     values ('product-photos',
       '20000000-0000-0000-0000-000000000001/60000000-0000-0000-0000-000000000001/b.jpg') $$,
  '42501', null, 'продавец фото не загружает'
);

-- Market отдаёт путь фото покупателю.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select has_column('public', 'products', 'photo_path', 'колонка есть');

select * from finish();
rollback;
