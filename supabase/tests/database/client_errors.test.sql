begin;
create extension if not exists pgtap with schema extensions;
select plan(6);

set local role anon;
set local request.jwt.claims = '{"role": "anon"}';
select throws_ok(
  $$ select public.report_client_errors('[]') $$, '42501', null,
  'без входа ошибки не принимаем');

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
create temp table batch (p jsonb);
grant all on batch to authenticated;
insert into batch values (jsonb_build_array(jsonb_build_object(
  'id', 'e7000000-0000-0000-0000-000000000001',
  'at', '2026-12-18T10:00:00Z', 'level', 'SEVERE', 'logger', 'cashier',
  'message', repeat('x', 5000), 'error', 'StateError', 'stack', '#0 main',
  'app_version', '0.1.0+1', 'platform', 'android')));

select is((select public.report_client_errors(p) from batch), 1, 'продавец прислал ошибку');
select is((select public.report_client_errors(p) from batch), 0, 'повтор пачки не дублирует');
select throws_ok(
  $$ select count(*) from public.client_errors $$, '42501', null,
  'читать ошибки продавец не может');

reset role;
select is(
  (select length(message) from public.client_errors
   where id = 'e7000000-0000-0000-0000-000000000001'),
  2000, 'длинное сообщение обрезано');
select is(
  (select user_id from public.client_errors
   where id = 'e7000000-0000-0000-0000-000000000001'),
  '10000000-0000-0000-0000-000000000002'::uuid, 'автор — тот, кто вошёл');

select * from finish();
rollback;
