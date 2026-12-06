-- Лента журнала: только руководителю, только изменённые поля.
begin;
create extension if not exists pgtap with schema extensions;
select plan(4);

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

update public.product_variants set sale_price_minor = 6500000
where id = '70000000-0000-0000-0000-000000000001';

select is(
  (select e -> 'changes' -> 'sale_price_minor' ->> 1
   from jsonb_array_elements(
     public.audit_feed('20000000-0000-0000-0000-000000000001')) e
   where e ->> 'entity' = 'product_variants' limit 1),
  '6500000', 'новая цена в ленте'
);
select is(
  (select count(*)::integer
   from jsonb_array_elements(
     public.audit_feed('20000000-0000-0000-0000-000000000001')) e,
     jsonb_object_keys(e -> 'changes') k
   where e ->> 'entity' = 'product_variants' and k = 'updated_at'),
  0, 'служебные поля не показываются'
);
select ok(
  jsonb_array_length(public.audit_feed(
    '20000000-0000-0000-0000-000000000001', now() - interval '100 years')) = 0,
  'курсор: старше — пусто'
);

set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$ select public.audit_feed('20000000-0000-0000-0000-000000000001') $$,
  '42501', null, 'продавец журнал не читает'
);

select * from finish();
rollback;
