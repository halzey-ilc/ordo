-- Гость видит витрины и ничего личного; ники и номер при регистрации.
begin;
create extension if not exists pgtap with schema extensions;
select plan(17);

insert into public.market_settings (org_id, showcase_enabled)
values ('20000000-0000-0000-0000-000000000001', true)
on conflict (org_id) do update set showcase_enabled = true;

-- ------------------------------------------------------------------ гость
set local role anon;
set local request.jwt.claims = '{"role": "anon"}';

select isnt_empty($$select 1 from public.market_search()$$, 'гость видит витрину');
select lives_ok($$select * from public.market_feed()$$, 'гость видит ленту');
select lives_ok($$select * from public.market_hours()$$, 'гость видит часы');
select lives_ok(
  $$select * from public.market_price_history(array[gen_random_uuid()])$$,
  'гость видит историю цен'
);
select throws_ok($$select * from public.market_my_orders()$$, '42501', null,
  'брони — только после входа');
select throws_ok($$select * from public.market_place_order('{}')$$, '42501', null,
  'забронировать без входа нельзя');
select throws_ok(
  $$select * from public.market_shop_contact('20000000-0000-0000-0000-000000000001')$$,
  '42501', null, 'телефон магазина гостю не показываем');
select throws_ok($$select * from public.nicknames_free(array['asan'])$$, '42501', null,
  'перебирать ники без входа нельзя');
select throws_ok($$select 1 from public.stock_balances$$, '42501', null,
  'склад гостю закрыт правами (0034)');

reset role;
update public.market_settings set showcase_enabled = false
where org_id = '20000000-0000-0000-0000-000000000001';
set local role anon;
select is_empty(
  $$select 1 from public.market_search() where org_id = '20000000-0000-0000-0000-000000000001'$$,
  'выключенная витрина не видна');
reset role;

-- -------------------------------------------------------------- покупатель
insert into auth.users (id, aud, role, raw_user_meta_data)
values ('90000000-0000-0000-0000-000000000001', 'authenticated', 'authenticated',
        '{"name": "  Айгуль Т  "}');
select is(
  (select full_name from public.profiles where id = '90000000-0000-0000-0000-000000000001'),
  'Айгуль Т', 'имя из Google и Telegram попало в профиль');

set local role authenticated;
set local request.jwt.claims = '{"sub": "90000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select is_empty($$select 1 from public.stock_balances$$, 'склад покупателю закрыт');
select is_empty($$select 1 from public.products$$, 'товары магазина покупателю закрыты');

-- -------------------------------------------------------------------- ники
select public.set_my_nickname('aigul');
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select results_eq(
  $$select public.nicknames_free(array['aigul', 'aigul_tsum', 'ordo', 'Плохой', 'aigul2'])$$,
  $$values ('aigul_tsum'), ('aigul2')$$,
  'занятые, служебные и неверные ники не предлагаем');
select throws_ok($$select public.set_my_nickname('aigul')$$, '23505', 'nickname_taken',
  'второй такой же ник взять нельзя');
select throws_ok($$select public.set_my_nickname('ordo_support')$$, '23505', 'nickname_taken',
  'служебный ник взять нельзя');

-- ------------------------------------------------------------------- номер
reset role;
update auth.users set phone = '996700111222'
where id = '90000000-0000-0000-0000-000000000001';
select is(
  (select phone from public.profiles where id = '90000000-0000-0000-0000-000000000001'),
  '996700111222', 'подтверждённый номер попал в профиль');

select * from finish();
rollback;
