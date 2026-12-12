-- Чаты: кто с кем может переписываться и что видит.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

-- В локальной базе могут быть живые чаты: тест начинает с пустых, откат их вернёт.
delete from public.interstore_deals;
delete from public.chats;

-- Владелец 001 и продавец 002 — один магазин, 003 — покупатель без магазина.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

select is(
  (select array_agg(user_id) from public.chat_contacts()),
  array['10000000-0000-0000-0000-000000000002'::uuid],
  'в контактах только коллеги, без себя и покупателей'
);

select is(
  public.chat_create('{"id": "c1000000-0000-0000-0000-000000000001", "kind": "direct",
    "member_ids": ["10000000-0000-0000-0000-000000000002"]}'),
  'c1000000-0000-0000-0000-000000000001'::uuid,
  'личный чат с продавцом создан'
);
select is(
  public.chat_create('{"id": "c1000000-0000-0000-0000-000000000099", "kind": "direct",
    "member_ids": ["10000000-0000-0000-0000-000000000002"]}'),
  'c1000000-0000-0000-0000-000000000001'::uuid,
  'второй личный чат с тем же человеком не создаётся'
);
select throws_ok(
  $$select public.chat_create('{"kind": "direct",
    "member_ids": ["10000000-0000-0000-0000-000000000003"]}')$$,
  '42501', null, 'постороннего в чат команды не добавить'
);
select throws_ok(
  $$select public.chat_create('{"kind": "group",
    "member_ids": ["10000000-0000-0000-0000-000000000002"]}')$$,
  '22023', null, 'группа без названия не создаётся'
);

select public.post_chat_message('{"id": "d1000000-0000-0000-0000-000000000001",
  "chat_id": "c1000000-0000-0000-0000-000000000001", "body": "Привет"}');
select public.post_chat_message('{"id": "d1000000-0000-0000-0000-000000000001",
  "chat_id": "c1000000-0000-0000-0000-000000000001", "body": "Привет"}');
select is(
  (select count(*)::integer from public.chat_messages
   where chat_id = 'c1000000-0000-0000-0000-000000000001'),
  1, 'повтор документа из очереди не создаёт дубль'
);
select is(
  (select last_message from public.chats where id = 'c1000000-0000-0000-0000-000000000001'),
  'Привет', 'превью последнего сообщения обновилось'
);

-- Покупатель пишет магазину.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';

select is(
  (select count(*)::integer from public.chat_messages),
  0, 'покупатель не видит чат команды'
);
select throws_ok(
  $$select public.post_chat_message('{"id": "d1000000-0000-0000-0000-000000000002",
    "chat_id": "c1000000-0000-0000-0000-000000000001", "body": "Можно?"}')$$,
  '42501', null, 'писать в чужой чат нельзя'
);

create temp table shop_chat as
select public.chat_open_shop('{"org_id": "20000000-0000-0000-0000-000000000001"}') as id;
select is(
  public.chat_open_shop('{"org_id": "20000000-0000-0000-0000-000000000001"}'),
  (select id from shop_chat),
  'повторное «Написать» открывает тот же чат'
);
select is(
  (select title from public.chats where id = (select id from shop_chat)),
  'Мобильный мир (демо)', 'чат назван по магазину'
);
select is(
  (select count(*)::integer from public.chat_members where chat_id = (select id from shop_chat)),
  3, 'в чате покупатель и все сотрудники магазина'
);
select is(
  (select display_name from public.chat_members
   where chat_id = (select id from shop_chat) and is_buyer),
  null, 'имя покупателя магазину не показываем'
);
select public.post_chat_message(format('{"id": "d1000000-0000-0000-0000-000000000003",
  "chat_id": "%s", "body": "Чёрный 128 есть?"}', (select id from shop_chat))::jsonb);

-- Продавец видит сообщение покупателя и отмечает прочитанным.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is(
  (select body from public.chat_messages where id = 'd1000000-0000-0000-0000-000000000003'),
  'Чёрный 128 есть?', 'продавец магазина видит сообщение покупателя'
);
select public.chat_mark_read(format('{"chat_id": "%s", "read_at": "%s"}',
  (select id from shop_chat), now())::jsonb);
select public.chat_mark_read(format('{"chat_id": "%s", "read_at": "2020-01-01T00:00:00Z"}',
  (select id from shop_chat))::jsonb);
select ok(
  (select last_read_at from public.chat_members
   where chat_id = (select id from shop_chat) and user_id = auth.uid()) > '2025-01-01',
  'старая отметка из очереди не откатывает прочитанное'
);

select is(
  (select count(*)::integer from pg_publication_tables
   where pubname = 'powersync'
     and tablename in ('chats', 'chat_members', 'chat_messages')),
  3, 'чаты публикуются для PowerSync'
);

select * from finish();
rollback;
