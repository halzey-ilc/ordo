-- Часы работы: ставит владелец, видят покупатели.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.market_set_hours('{"org_id": "20000000-0000-0000-0000-000000000001",
  "opens_at": "10:00", "closes_at": "20:00"}');
select is(
  (select closes_at from public.market_hours()
   where org_id = '20000000-0000-0000-0000-000000000001'),
  '20:00', 'часы видны'
);
select throws_ok(
  $$select public.market_set_hours('{"org_id": "20000000-0000-0000-0000-000000000001",
    "opens_at": "10:00", "closes_at": ""}')$$,
  '23514', null, 'одно время без другого не сохранить'
);
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$select public.market_set_hours('{"org_id": "20000000-0000-0000-0000-000000000001",
    "opens_at": "09:00", "closes_at": "21:00"}')$$,
  '42501', null, 'продавец часы не меняет'
);
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
select public.market_set_hours('{"org_id": "20000000-0000-0000-0000-000000000001"}');
select is(
  (select count(*)::integer from public.market_hours()
   where org_id = '20000000-0000-0000-0000-000000000001'),
  0, 'часы можно убрать'
);

select * from finish();
rollback;
