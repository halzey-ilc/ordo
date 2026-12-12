-- Инкогнито, ответы, карточки, рассылка, история цен и телефон магазина.
begin;
create extension if not exists pgtap with schema extensions;
select plan(23);

-- В локальной базе могут быть живые чаты: тест начинает с пустых, откат их вернёт.
delete from public.chat_broadcasts;
delete from public.interstore_deals;
delete from public.chats;

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

select public.chat_create('{"id": "c2000000-0000-0000-0000-000000000001", "kind": "direct",
  "member_ids": ["10000000-0000-0000-0000-000000000002"]}');
create temp table made as
select public.chat_create('{"id": "c2000000-0000-0000-0000-000000000002", "kind": "direct",
  "ttl_seconds": 86400, "member_ids": ["10000000-0000-0000-0000-000000000002"]}') as id;
select is(
  (select id from made),
  (select id from public.chats where ttl_seconds is not null limit 1),
  'инкогнито — отдельный чат с тем же человеком'
);
create temp table secret as select id from public.chats where ttl_seconds is not null limit 1;
create temp table plain as select public.chat_create('{"kind": "direct",
  "member_ids": ["10000000-0000-0000-0000-000000000002"]}') as id;
select isnt((select id from secret), (select id from plain), 'обычный чат не стал инкогнито');
select throws_ok(
  $$select public.chat_create('{"kind": "group", "title": "Т", "ttl_seconds": 3600,
    "member_ids": ["10000000-0000-0000-0000-000000000002"]}')$$,
  '22023', null, 'группы инкогнито не бывает'
);

select public.post_chat_message(format('{"id": "d2000000-0000-0000-0000-000000000001",
  "chat_id": "%s", "body": "Секрет"}', (select id from secret))::jsonb);
select ok(
  (select expires_at > now() from public.chat_messages
   where id = 'd2000000-0000-0000-0000-000000000001'),
  'у сообщения инкогнито есть срок'
);
select is(
  (select last_message from public.chats where id = (select id from secret)),
  null, 'текст инкогнито не попадает в превью'
);
select throws_ok(
  format($$select public.post_chat_message('{"id": "d2000000-0000-0000-0000-000000000002",
    "chat_id": "%s", "body": "Фото", "kind": "photo", "meta": {"path": "%s/a/b.jpg"}}')$$,
    (select id from secret), (select id from secret)),
  '22023', null, 'файлы в инкогнито не принимаем'
);

-- Голосовое инкогнито: файл открыт, пока живо сообщение.
select public.post_chat_message(format('{"id": "d2000000-0000-0000-0000-0000000000a1",
  "chat_id": "%s", "body": "Голос", "kind": "voice", "meta": {"path": "%s/v.m4a"}}',
  (select id from secret), (select id from secret))::jsonb);
select ok(
  private.chat_file_open((select id from secret) || '/v.m4a', 'x', now() - interval '2 hours'),
  'голос слышно, пока сообщение живо'
);
reset role;
update public.chat_messages set expires_at = now() - interval '1 second'
where id = 'd2000000-0000-0000-0000-0000000000a1';
set local role authenticated;
select ok(
  not private.chat_file_open((select id from secret) || '/v.m4a', 'x', now() - interval '2 hours'),
  'после срока файл закрыт'
);

reset role;
update public.chat_messages set expires_at = now() - interval '1 second'
where id = 'd2000000-0000-0000-0000-000000000001';
set local role authenticated;

select public.post_chat_message(format('{"id": "d2000000-0000-0000-0000-000000000003",
  "chat_id": "%s", "body": "iPhone", "kind": "item", "meta": {"title": "iPhone"}}',
  (select id from plain))::jsonb);
select is(
  (select count(*)::integer from public.chat_messages
   where id = 'd2000000-0000-0000-0000-000000000001'),
  0, 'истёкшее сообщение удалено'
);
select public.post_chat_message(format('{"id": "d2000000-0000-0000-0000-000000000004",
  "chat_id": "%s", "body": "Беру", "reply_to": "d2000000-0000-0000-0000-000000000003"}',
  (select id from plain))::jsonb);
select is(
  (select reply_to from public.chat_messages where id = 'd2000000-0000-0000-0000-000000000004'),
  'd2000000-0000-0000-0000-000000000003'::uuid, 'ответ помнит сообщение'
);
select throws_ok(
  format($$select public.post_chat_message('{"id": "d2000000-0000-0000-0000-000000000005",
    "chat_id": "%s", "body": "Фото", "kind": "photo", "meta": {"path": "чужой/a.jpg"}}')$$,
    (select id from plain)),
  '22023', null, 'чужой файл не приложить'
);

-- Видео, файл, «в сети», скрытие.
select lives_ok(
  format($$select public.post_chat_message('{"id": "d2000000-0000-0000-0000-000000000006",
    "chat_id": "%s", "body": "Видео", "kind": "video", "meta": {"path": "%s/a.mp4"}}')$$,
    (select id from plain), (select id from plain)),
  'видео из своего чата принимаем'
);
select throws_ok(
  format($$select public.post_chat_message('{"id": "d2000000-0000-0000-0000-000000000007",
    "chat_id": "%s", "body": "Файл", "kind": "file", "meta": {"path": "чужой/a.pdf"}}')$$,
    (select id from plain)),
  '22023', null, 'чужой документ не приложить'
);
select public.chat_hide(format('{"chat_id": "%s", "at": "2999-01-01T00:00:00Z"}',
  (select id from plain))::jsonb);
select ok(
  (select hidden_at <= now() from public.chat_members
   where chat_id = (select id from plain)
     and user_id = '10000000-0000-0000-0000-000000000001'),
  'скрыть чат на будущее нельзя'
);
select public.chat_presence('{}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is(
  (select count(*)::integer from public.chat_presence(
    array['10000000-0000-0000-0000-000000000001'::uuid])),
  1, 'коллега видит, что я в сети'
);
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select is(
  (select count(*)::integer from public.chat_presence(
    array['10000000-0000-0000-0000-000000000001'::uuid])),
  0, 'посторонний не видит'
);

-- Рассылка.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';
select public.chat_open_shop('{"org_id": "20000000-0000-0000-0000-000000000001"}');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$select public.chat_broadcast('{"id": "b2000000-0000-0000-0000-000000000001",
    "org_id": "20000000-0000-0000-0000-000000000001", "body": "Скидки"}')$$,
  '42501', null, 'продавец рассылку не делает'
);
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select ok(
  public.chat_broadcast('{"id": "b2000000-0000-0000-0000-000000000001",
    "org_id": "20000000-0000-0000-0000-000000000001", "body": "Скидки"}') >= 1,
  'рассылка дошла до покупателя'
);
select throws_ok(
  $$select public.chat_broadcast('{"id": "b2000000-0000-0000-0000-000000000002",
    "org_id": "20000000-0000-0000-0000-000000000001", "body": "Ещё"}')$$,
  'P0001', 'broadcast_too_often', 'не чаще раза в сутки'
);

-- Цена упала и телефон магазина.
select public.market_set_contact('{"org_id": "20000000-0000-0000-0000-000000000001",
  "phone": "+996 555 00-00-01"}');
select is(
  (select phone from public.market_shop_contact('20000000-0000-0000-0000-000000000001')),
  '+996555000001', 'телефон виден покупателям'
);
select public.market_set_contact('{"org_id": "20000000-0000-0000-0000-000000000001",
  "phone": "+996 555 00-00-01", "name": " Нурлан "}');
select public.market_set_contact('{"org_id": "20000000-0000-0000-0000-000000000001",
  "phone": "+996 555 00-00-01"}');
select is(
  (select name from public.market_shop_contact('20000000-0000-0000-0000-000000000001')),
  'Нурлан', 'старое приложение имя не стирает'
);
reset role;
create temp table priced as
select b.variant_id as id from public.stock_balances b
join public.product_variants v on v.id = b.variant_id
where b.org_id = '20000000-0000-0000-0000-000000000001' and b.qty > 0
  and v.sale_price_minor - 100 >= v.min_price_minor limit 1;
grant select on priced to authenticated;
update public.product_variants set sale_price_minor = sale_price_minor - 100
where id = (select id from priced);
set local role authenticated;
select ok(
  exists (select 1 from public.market_feed()
          where kind = 'drop' and variant_id = (select id from priced)),
  'снижение цены попало в ленту'
);
select is(
  (select count(*)::integer from public.market_price_history(
    array[(select id from priced)])),
  2, 'история хранит обе цены'
);

select * from finish();
rollback;
