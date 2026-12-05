-- Онбординг: create_organization.
begin;
create extension if not exists pgtap with schema extensions;
select plan(8);

-- Новый пользователь без магазина.
insert into auth.users (instance_id, id, aud, role, phone, phone_confirmed_at,
                        created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', '10000000-0000-0000-0000-000000000009',
        'authenticated', 'authenticated', '996555000009', now(), now(), now());

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000009", "role": "authenticated"}';

create temp table created (org uuid) on commit drop;
grant all on created to authenticated;
insert into created
select public.create_organization('Телефоны у Азамата', 'electronics', 'ЦУМ, 3 этаж', '', 'Азамат');

select is(
  (select count(*)::integer from public.organizations where id = (select org from created)),
  1, 'магазин создан и виден владельцу'
);
select is(
  (select role from public.memberships where org_id = (select org from created)),
  'owner', 'создатель — владелец'
);
select is(
  (select name from public.locations where org_id = (select org from created)),
  'ЦУМ, 3 этаж', 'первая точка создана'
);
select is(
  (select address from public.locations where org_id = (select org from created)),
  null, 'пустой адрес сохраняется как null'
);
select is(
  (select full_name from public.profiles where id = '10000000-0000-0000-0000-000000000009'),
  'Азамат', 'имя владельца в профиле'
);
select is(
  (select array_agg(key order by key) from public.custom_fields
   where org_id = (select org from created)),
  array['color', 'memory_gb'], 'поля ниши техники созданы'
);
select is(
  public.create_organization('Второй', 'electronics', 'Точка'),
  (select org from created),
  'повторный вызов возвращает тот же магазин'
);

reset role;
set local request.jwt.claims = '{}';
select throws_ok(
  $$ select public.create_organization('X', 'electronics', 'Y') $$,
  '42501', null, 'без входа магазин не создать'
);

select * from finish();
rollback;
