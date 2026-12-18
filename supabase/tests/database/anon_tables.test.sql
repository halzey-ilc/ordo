begin;
select plan(3);

select is(
  (select count(*)::int from information_schema.role_table_grants
   where grantee = 'anon' and table_schema = 'public'),
  0,
  'у гостя нет прав ни на одну таблицу'
);

set local role anon;
set local request.jwt.claims = '{"role": "anon"}';

select throws_ok(
  'select count(*) from public.sales',
  '42501',
  null,
  'продажи гостю закрыты правами, а не только RLS'
);

select lives_ok(
  $$select * from public.market_search('', null, 5)$$,
  'Маркет для гостя работает'
);

select * from finish();
rollback;
