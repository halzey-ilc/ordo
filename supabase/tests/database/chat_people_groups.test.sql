-- Ники, роли в группе, вход по коду, закреп, правка, отметки и личные
-- настройки чата.
begin;
create extension if not exists pgtap with schema extensions;
select plan(32);

delete from public.interstore_deals;
delete from public.chats;
update public.profiles set full_name = 'Азамат'
where id = '10000000-0000-0000-0000-000000000001';

set local role authenticated;

-- Ник.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is(public.set_my_nickname('@Azamat_TSUM'), 'azamat_tsum', 'ник хранится строчными');
select throws_ok($$select public.set_my_nickname('1ab')$$, '22023', 'nickname_invalid', 'короткий ник не принимаем');
select throws_ok($$select public.set_my_nickname('support')$$, '23505', 'nickname_taken', 'служебный ник занят');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select throws_ok($$select public.set_my_nickname('AZAMAT_tsum')$$, '23505', 'nickname_taken', 'чужой ник не занять другим регистром');
select throws_ok($$select * from public.chat_find_by_nickname('aza')$$, '22023', null, 'по трём буквам не ищем');
select is((select full_name from public.chat_find_by_nickname('@Azamat')), 'Азамат', 'находится по началу ника');
select is_empty($$select * from public.chat_find_by_nickname('azamatxtsum')$$, 'подчёркивание — не любой символ');
select lives_ok(
  $$select public.chat_create('{"id": "c4000000-0000-0000-0000-000000000009", "kind": "direct",
    "member_ids": ["10000000-0000-0000-0000-000000000001"]}')$$,
  'найденному по нику можно написать');
select is((select nickname from public.chat_members
  where chat_id = 'c4000000-0000-0000-0000-000000000009'
    and user_id = '10000000-0000-0000-0000-000000000001'), 'azamat_tsum', 'ник виден в составе чата');

-- Группа: код, роли.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.chat_create('{"id": "c4000000-0000-0000-0000-000000000001", "kind": "group",
  "title": "Этажи", "member_ids": ["10000000-0000-0000-0000-000000000002"]}');
select set_config('test.code', public.chat_group_code('{"chat_id": "c4000000-0000-0000-0000-000000000001"}'), true);
select is(public.chat_group_code('{"chat_id": "c4000000-0000-0000-0000-000000000001"}'),
  current_setting('test.code'), 'код не меняется сам');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select is(public.chat_join('{"code": "НЕТТАКОГО"}'), null, 'неверный код — пусто');
select is(public.chat_join(jsonb_build_object('code', lower(current_setting('test.code')))),
  'c4000000-0000-0000-0000-000000000001'::uuid, 'по коду входит любой, кому его дали');
select throws_ok($$select public.chat_group_code('{"chat_id": "c4000000-0000-0000-0000-000000000001"}')$$,
  '42501', null, 'код выдаёт администратор');
select throws_ok($$select public.chat_group_admin('{"chat_id": "c4000000-0000-0000-0000-000000000001",
  "user_id": "10000000-0000-0000-0000-000000000003", "admin": true}')$$,
  '42501', null, 'сам себя администратором не назначишь');
select lives_ok(
  $$select public.chat_create('{"kind": "direct", "member_ids": ["10000000-0000-0000-0000-000000000002"]}')$$,
  'соседу по группе можно написать лично');

-- Сообщения.
select public.post_chat_message('{"id": "d4000000-0000-0000-0000-000000000001",
  "chat_id": "c4000000-0000-0000-0000-000000000001", "body": "Превет"}');
select public.chat_message_edit('{"id": "d4000000-0000-0000-0000-000000000001", "body": "Привет"}');
select is((select body || (edited_at is not null)::text from public.chat_messages
  where id = 'd4000000-0000-0000-0000-000000000001'), 'Приветtrue', 'своё правится с пометкой');
select is((select last_message from public.chats where id = 'c4000000-0000-0000-0000-000000000001'),
  'Привет', 'превью тоже исправлено');
select throws_ok($$select public.chat_pin('{"chat_id": "c4000000-0000-0000-0000-000000000001",
  "message_id": "d4000000-0000-0000-0000-000000000001"}')$$, '42501', null, 'закрепляет администратор');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok($$select public.chat_message_edit('{"id": "d4000000-0000-0000-0000-000000000001", "body": "x"}')$$,
  '42501', null, 'чужое не исправить');
select throws_ok($$select public.chat_message_delete('{"id": "d4000000-0000-0000-0000-000000000001"}')$$,
  '42501', null, 'чужое участник не удаляет');
select public.chat_react('{"id": "e4000000-0000-0000-0000-000000000001",
  "message_id": "d4000000-0000-0000-0000-000000000001", "code": "like"}');
select public.chat_react('{"id": "e4000000-0000-0000-0000-000000000002",
  "message_id": "d4000000-0000-0000-0000-000000000001", "code": "heart"}');
select is((select string_agg(code, ',') from public.chat_reactions), 'heart', 'отметка одна, новая заменяет старую');
select public.chat_prefs_set('{"chat_id": "c4000000-0000-0000-0000-000000000001", "muted": true}');
select public.chat_prefs_set('{"chat_id": "c4000000-0000-0000-0000-000000000001", "pinned": true}');
select ok((select muted and pinned_at is not null from public.chat_prefs), 'закреп не сбрасывает «без звука»');
select public.chat_mark_read(jsonb_build_object(
  'chat_id', 'c4000000-0000-0000-0000-000000000001', 'read_at', now()));
select ok((select muted and read_at = now() from public.chat_prefs), 'прочитано хранится рядом и ничего не сбивает');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is_empty($$select 1 from public.chat_prefs where user_id <> auth.uid()$$, 'чужие настройки не видны');
select public.chat_pin('{"chat_id": "c4000000-0000-0000-0000-000000000001",
  "message_id": "d4000000-0000-0000-0000-000000000001"}');
select public.chat_message_delete('{"id": "d4000000-0000-0000-0000-000000000001"}');
select is((select body || (deleted_at is not null)::text from public.chat_messages
  where id = 'd4000000-0000-0000-0000-000000000001'), 'Сообщение удаленоtrue', 'администратор убирает чужое, след остаётся');
select is((select pinned_message_id from public.chats where id = 'c4000000-0000-0000-0000-000000000001'),
  null, 'удалённое открепляется');
select is_empty('select 1 from public.chat_reactions', 'отметки ушли с сообщением');

select public.chat_group_update('{"chat_id": "c4000000-0000-0000-0000-000000000001", "admins_only": true}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select throws_ok($$select public.post_chat_message('{"id": "d4000000-0000-0000-0000-000000000002",
  "chat_id": "c4000000-0000-0000-0000-000000000001", "body": "Реклама"}')$$,
  '42501', null, 'пишут только администраторы');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select lives_ok($$select public.post_chat_message('{"id": "d4000000-0000-0000-0000-000000000003",
  "chat_id": "c4000000-0000-0000-0000-000000000001", "body": "Объявление"}')$$, 'администратор пишет');
select public.chat_group_remove('{"chat_id": "c4000000-0000-0000-0000-000000000001",
  "user_id": "10000000-0000-0000-0000-000000000003"}');
select public.chat_group_remove('{"chat_id": "c4000000-0000-0000-0000-000000000001"}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is((select created_by from public.chats where id = 'c4000000-0000-0000-0000-000000000001'),
  '10000000-0000-0000-0000-000000000002'::uuid, 'создатель ушёл — группа не осталась без хозяина');

-- Покупатель без согласия не выдаёт магазину и ник.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select public.set_my_nickname('janara_b');
select public.chat_open_shop('{"org_id": "20000000-0000-0000-0000-000000000001"}');
select is((select m.nickname from public.chat_members m join public.chats c on c.id = m.chat_id
  where c.kind = 'customer' and m.is_buyer), null, 'ник покупателя магазину не виден');
select public.update_my_profile('{"show_to_shops": true}');
select is((select m.nickname from public.chat_members m join public.chats c on c.id = m.chat_id
  where c.kind = 'customer' and m.is_buyer), 'janara_b', 'с согласием виден');

select * from finish();
rollback;
