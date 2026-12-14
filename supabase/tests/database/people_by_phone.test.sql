-- Выбор при регистрации и чат с человеком по номеру.
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

delete from public.interstore_deals;
delete from public.chats;

-- 001 — владелец, 003 — покупатель без магазина.
update public.profiles set phone = '996700900001', full_name = 'Азамат'
where id = '10000000-0000-0000-0000-000000000001';
update public.profiles set phone = '+996700900003', full_name = 'Жанара'
where id = '10000000-0000-0000-0000-000000000003';

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';

select public.update_my_profile('{"account_kind": "buyer"}');
select is(
  (select account_kind from public.profiles
   where id = '10000000-0000-0000-0000-000000000003'),
  'buyer', 'выбор сохранён'
);
select is_empty('select id from public.organizations',
  'покупателю магазины не видны');
select is_empty('select id from public.serial_units',
  'покупателю склад не виден');
select throws_ok(
  $$select public.update_my_profile('{"account_kind": "owner"}')$$,
  '23514', null, 'выдуманный вид не принимаем'
);

select throws_ok(
  $$select public.chat_create('{"kind": "direct",
    "member_ids": ["10000000-0000-0000-0000-000000000001"]}')$$,
  '42501', null, 'незнакомому написать нельзя'
);
select throws_ok(
  $$select * from public.chat_find_person('9967009')$$,
  '22023', null, 'часть номера не ищем'
);
select is_empty(
  $$select * from public.chat_find_person('+996 700 999 999')$$,
  'нет такого человека — пусто'
);
select is(
  (select full_name from public.chat_find_person('+996 700 900 001')),
  'Азамат', 'номер находится в любом написании'
);
select lives_ok(
  $$select public.chat_create('{"id": "c3000000-0000-0000-0000-000000000001",
    "kind": "direct", "member_ids": ["10000000-0000-0000-0000-000000000001"]}')$$,
  'найденному можно написать'
);
select is(
  (select role from public.chat_contacts()
   where user_id = '10000000-0000-0000-0000-000000000001'),
  'person', 'он появился в контактах без магазина'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is(
  (select full_name from public.chat_contacts() where role = 'person'),
  'Жанара', 'собеседник видит, кто написал'
);
select throws_ok(
  'select * from private.phone_lookups', '42501', null,
  'журнал поисков с телефона не прочитать'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select public.update_my_profile('{"findable_by_phone": false}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is_empty(
  $$select * from public.chat_find_person('996700900003')$$,
  'кто запретил себя искать, не находится'
);
do $$
begin
  for i in 1..19 loop
    perform public.chat_find_person('996700999999');
  end loop;
end;
$$;
select throws_ok(
  $$select * from public.chat_find_person('996700999999')$$,
  '22023', 'lookup_too_often', 'перебор номеров остановлен'
);

select * from finish();
rollback;
