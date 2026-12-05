-- Приглашения: create_invitation и accept_invitation.
begin;
create extension if not exists pgtap with schema extensions;
select plan(13);

-- Новый сотрудник и ещё один пользователь без магазина.
insert into auth.users (instance_id, id, aud, role, phone, phone_confirmed_at,
                        created_at, updated_at)
values
  ('00000000-0000-0000-0000-000000000000', '10000000-0000-0000-0000-000000000011',
   'authenticated', 'authenticated', '996555000011', now(), now(), now()),
  ('00000000-0000-0000-0000-000000000000', '10000000-0000-0000-0000-000000000012',
   'authenticated', 'authenticated', '996555000012', now(), now(), now());

create temp table codes (kind text, code text) on commit drop;
grant all on codes to authenticated;

set local role authenticated;

-- Владелец демо-магазина приглашает продавца в точку 1.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
insert into codes
select 'seller', code from public.create_invitation(
  '20000000-0000-0000-0000-000000000001', 'seller',
  array['30000000-0000-0000-0000-000000000001']::uuid[]);
insert into codes
select 'admin', code from public.create_invitation(
  '20000000-0000-0000-0000-000000000001', 'admin', '{}');

select matches(
  (select code from codes where kind = 'seller'),
  '^[0-9A-HJKMNP-TV-Z]{10}$', 'код из 10 символов без похожих букв'
);
select throws_ok(
  $$ select * from public.create_invitation(
       '20000000-0000-0000-0000-000000000001', 'seller', '{}') $$,
  'P0001', 'no_locations', 'продавцу нужна хотя бы одна точка'
);
select throws_ok(
  $$ select * from public.create_invitation(
       '20000000-0000-0000-0000-000000000001', 'seller',
       array['30000000-0000-0000-0000-0000000000ff']::uuid[]) $$,
  'P0001', 'foreign_location', 'чужую точку не выдать'
);

-- Продавец приглашать не может.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select throws_ok(
  $$ select * from public.create_invitation(
       '20000000-0000-0000-0000-000000000001', 'seller',
       array['30000000-0000-0000-0000-000000000001']::uuid[]) $$,
  '42501', null, 'продавец не приглашает'
);
select throws_ok(
  $$ select public.accept_invitation((select code from codes where kind = 'seller')) $$,
  'P0001', 'already_member', 'участник магазина не принимает второе приглашение'
);

-- Новый пользователь принимает приглашение; код вводит строчными.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000011", "role": "authenticated"}';
select is(
  public.accept_invitation(lower((select code from codes where kind = 'seller')), 'Бекжан'),
  '20000000-0000-0000-0000-000000000001'::uuid, 'приглашение принято'
);
select is(
  (select role from public.memberships
   where user_id = '10000000-0000-0000-0000-000000000011'),
  'seller', 'роль из приглашения'
);
select is(
  (select array_agg(location_id) from public.membership_locations ml
   join public.memberships m on m.id = ml.membership_id
   where m.user_id = '10000000-0000-0000-0000-000000000011'),
  array['30000000-0000-0000-0000-000000000001']::uuid[], 'точки из приглашения'
);
select is(
  (select full_name from public.profiles where id = '10000000-0000-0000-0000-000000000011'),
  'Бекжан', 'имя сотрудника в профиле'
);
select is(
  public.accept_invitation((select code from codes where kind = 'seller')),
  '20000000-0000-0000-0000-000000000001'::uuid, 'повтор после обрыва связи не ломается'
);

-- Второй пользователь: код уже использован, неизвестный код, истёкший код.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000012", "role": "authenticated"}';
select throws_ok(
  $$ select public.accept_invitation((select code from codes where kind = 'seller')) $$,
  'P0001', 'invite_used', 'код одноразовый'
);
select throws_ok(
  $$ select public.accept_invitation('0000000000') $$,
  'P0001', 'invite_not_found', 'неизвестный код'
);

reset role;
update public.invitations set expires_at = now() - interval '1 minute'
where role = 'admin';
set local role authenticated;
select throws_ok(
  $$ select public.accept_invitation((select code from codes where kind = 'admin')) $$,
  'P0001', 'invite_expired', 'истёкший код'
);

select * from finish();
rollback;
