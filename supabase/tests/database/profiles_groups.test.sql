-- Профиль с фото и настройка групп: кто что видит и может менять.
begin;
create extension if not exists pgtap with schema extensions;
select plan(14);

delete from public.interstore_deals;
delete from public.chats;

-- Владелец 001 и продавец 002 — один магазин, 003 — покупатель без магазина.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

select public.chat_create('{"id": "c2000000-0000-0000-0000-000000000001", "kind": "group",
  "title": "Смена", "member_ids": ["10000000-0000-0000-0000-000000000002"]}');

select throws_ok(
  $$select public.update_my_profile('{"avatar_path": "10000000-0000-0000-0000-000000000002/aaaaaaaa-0000-0000-0000-000000000001.jpg"}')$$,
  '23514', null, 'чужой файл своим фото не поставить'
);
select public.update_my_profile('{"full_name": "Азамат Б.",
  "avatar_path": "10000000-0000-0000-0000-000000000001/aaaaaaaa-0000-0000-0000-000000000001.jpg"}');
select is(
  (select display_name || '|' || avatar_path from public.chat_members
   where user_id = '10000000-0000-0000-0000-000000000001'),
  'Азамат Б.|10000000-0000-0000-0000-000000000001/aaaaaaaa-0000-0000-0000-000000000001.jpg',
  'имя и фото обновились в существующих чатах'
);
select ok(
  private.can_see_avatar('10000000-0000-0000-0000-000000000001/aaaaaaaa-0000-0000-0000-000000000001.jpg'),
  'своё фото видно'
);

-- Покупатель пишет магазину: по умолчанию он без имени и фото.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select ok(
  not private.can_see_avatar('10000000-0000-0000-0000-000000000001/aaaaaaaa-0000-0000-0000-000000000001.jpg'),
  'постороннему фото не видно'
);
select public.chat_open_shop(
  '{"org_id": "20000000-0000-0000-0000-000000000001"}');
select public.update_my_profile('{"full_name": "Жанара",
  "avatar_path": "10000000-0000-0000-0000-000000000003/aaaaaaaa-0000-0000-0000-000000000003.jpg"}');
select is(
  (select coalesce(display_name, '') || coalesce(avatar_path, '') from public.chat_members
   where user_id = '10000000-0000-0000-0000-000000000003'),
  '', 'без согласия магазин не видит ни имени, ни фото'
);
select public.update_my_profile('{"show_to_shops": true}');
select is(
  (select display_name from public.chat_members
   where user_id = '10000000-0000-0000-0000-000000000003'),
  'Жанара', 'с согласием магазин видит имя'
);
select public.update_my_profile('{"show_to_shops": false}');
select is(
  (select coalesce(display_name, '') || coalesce(avatar_path, '') from public.chat_members
   where user_id = '10000000-0000-0000-0000-000000000003'),
  '', 'согласие можно отозвать'
);
select throws_ok(
  $$select public.chat_group_update('{"chat_id": "c2000000-0000-0000-0000-000000000001", "title": "Взлом"}')$$,
  '42501', null, 'посторонний группу не меняет'
);

-- Продавец — участник группы, но не её создатель: менять группу может
-- администратор (0032).
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$select public.chat_group_update('{"chat_id": "c2000000-0000-0000-0000-000000000001", "title": "Моя"}')$$,
  '42501', null, 'простой участник группу не меняет'
);
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.chat_group_admin('{"chat_id": "c2000000-0000-0000-0000-000000000001",
  "user_id": "10000000-0000-0000-0000-000000000002", "admin": true}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select public.chat_group_update('{"chat_id": "c2000000-0000-0000-0000-000000000001",
  "title": "Смена ЦУМ", "photo_path": "10000000-0000-0000-0000-000000000002/aaaaaaaa-0000-0000-0000-000000000002.jpg"}');
select is(
  (select title || '|' || photo_path from public.chats
   where id = 'c2000000-0000-0000-0000-000000000001'),
  'Смена ЦУМ|10000000-0000-0000-0000-000000000002/aaaaaaaa-0000-0000-0000-000000000002.jpg',
  'администратор меняет название и фото'
);
select throws_ok(
  $$select public.chat_group_remove('{"chat_id": "c2000000-0000-0000-0000-000000000001",
    "user_id": "10000000-0000-0000-0000-000000000001"}')$$,
  '42501', null, 'администратор не убирает создателя'
);
select throws_ok(
  $$select public.chat_group_add('{"chat_id": "c2000000-0000-0000-0000-000000000001",
    "member_ids": ["10000000-0000-0000-0000-000000000003"]}')$$,
  '42501', null, 'постороннего в группу не добавить'
);
select public.chat_group_remove('{"chat_id": "c2000000-0000-0000-0000-000000000001"}');
select is(
  (select count(*)::integer from public.chats
   where id = 'c2000000-0000-0000-0000-000000000001'),
  0, 'после выхода группа не видна'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is(
  (select avatar_path from public.chat_contacts()),
  null, 'у коллеги без фото в контактах пусто'
);

select * from finish();
rollback;
