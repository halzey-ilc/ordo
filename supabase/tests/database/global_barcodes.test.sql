-- Общая база штрихкодов: учится на товарах магазинов, ищет по скану.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

-- Демо-магазин уже завёл чехол со штрихкодом 4600000000017.
set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000003", "role": "authenticated"}';

select is(
  public.barcode_lookup('4600000000017') ->> 'name',
  'Чехол силиконовый iPhone 15', 'покупатель другого магазина находит название'
);
select is(
  public.barcode_lookup(' 4600000000017 ') ->> 'tracking',
  'quantity', 'и способ учёта'
);
select is(public.barcode_lookup('4600000000099'), null, 'чужого кода нет');

reset role;
set local role anon;
set local request.jwt.claims = '{"role": "anon"}';
select throws_ok(
  $$ select public.barcode_lookup('4600000000017') $$,
  '42501', null, 'анонимно база закрыта'
);

select * from finish();
rollback;
