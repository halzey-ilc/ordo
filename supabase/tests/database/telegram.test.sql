-- Telegram владельцу: привязка по ссылке, тревога сразу, отчёт вечером.
-- Сеть не трогаем: смотрим, что легло в очередь pg_net, и подкладываем
-- «ответ» Telegram в net._http_response.
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

create temp view sent as
  select convert_from(body, 'utf8')::jsonb as body
  from net.http_request_queue where url like '%/sendMessage';
grant select on sent to authenticated;

-- Без бота ничего не уходит и ссылку не дают.
select lives_ok($$ select private.telegram_poll(); select private.telegram_daily() $$,
  'без токена опрос и отчёт ничего не делают');
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select throws_ok($$ select public.telegram_link('20000000-0000-0000-0000-000000000001') $$,
  'P0001', 'telegram_not_configured', 'без бота ссылки нет');
reset role;

select vault.create_secret('123:test', 'telegram_bot_token');
select vault.create_secret('ordo_test_bot', 'telegram_bot_username');

-- Продавцу ссылку не дают: в отчёте прибыль.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok($$ select public.telegram_link('20000000-0000-0000-0000-000000000001') $$,
  '42501', null, 'продавцу Telegram-отчёт не подключить');

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
create temp table link as
  select public.telegram_link('20000000-0000-0000-0000-000000000001') as url;
select matches((select url from link), '^https://t\.me/ordo_test_bot\?start=[0-9a-f]{12}$',
  'владелец получает ссылку на бота с кодом');
reset role;

-- Первый опрос: просит getUpdates.
select private.telegram_poll();
select is((select count(*)::int from net.http_request_queue where url like '%/getUpdates%'), 1,
  'опрос отправил getUpdates');

-- Telegram ответил: человек нажал Start по ссылке.
insert into net._http_response (id, status_code, content, created)
select request_id, 200, jsonb_build_object('ok', true, 'result', jsonb_build_array(
  jsonb_build_object('update_id', 41, 'message', jsonb_build_object(
    'text', '/start ' || substring(url from 'start=(.*)$'),
    'chat', jsonb_build_object('id', 777))))
)::text, now()
from private.telegram_state, link;
select private.telegram_poll();

select is((select telegram_chat_id from public.notification_settings
  where user_id = '10000000-0000-0000-0000-000000000001'), '777', 'чат привязан');
select is((select update_offset from private.telegram_state), 42::bigint,
  'следующий опрос не повторит то же сообщение');
select ok(exists(select 1 from sent where body ->> 'chat_id' = '777'
  and body ->> 'text' like '%Ordo подключён%'), 'бот ответил «подключён»');
select is((select telegram_link_code from public.notification_settings
  where user_id = '10000000-0000-0000-0000-000000000001'), null,
  'код одноразовый');

-- Тревога уходит сразу.
insert into public.alerts (org_id, kind, severity, payload) values
  ('20000000-0000-0000-0000-000000000001', 'sale_cancelled_after_payment',
   'critical', '{"total_minor": 5290000}');
select ok(exists(select 1 from sent where body ->> 'text' like '%Чек отменён после оплаты%'
  and body ->> 'text' like '%52 900 сом%'), 'тревога пришла в Telegram с суммой');

-- Отчёт: время пришло — уходит один раз за день.
update public.notification_settings set daily_report_time = '00:00'
  where user_id = '10000000-0000-0000-0000-000000000001';
select private.telegram_daily();
select private.telegram_daily();
create temp view report as
  select body ->> 'text' as text from sent where body ->> 'text' ~ ' · \d\d\.\d\d';
select is((select count(*)::int from report), 1,
  'отчёт за день уходит один раз');
select ok((select text from report) ~ '(Выручка|Продаж сегодня не было)'
  and (select text from report) ~ 'Тревог', 'в отчёте выручка и тревоги');

select is(private.tg_money(123456700), '1 234 567 сом', 'деньги с пробелами');

select * from finish();
rollback;
