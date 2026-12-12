-- Штрафы: назначает руководитель, продавец видит свои, задним числом не правят.
begin;
create extension if not exists pgtap with schema extensions;
select plan(11);

insert into public.alerts (id, org_id, kind)
values ('a9000000-0000-0000-0000-000000000001',
        '20000000-0000-0000-0000-000000000001', 'cash_mismatch');

set local role authenticated;
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';

select lives_ok($$
  insert into public.fines (id, org_id, membership_id, alert_id, reason, amount_minor)
  values ('f9000000-0000-0000-0000-000000000001',
          '20000000-0000-0000-0000-000000000001',
          '40000000-0000-0000-0000-000000000002',
          'a9000000-0000-0000-0000-000000000001', 'cash_mismatch', 50000)
$$, 'владелец назначает штраф продавцу');
select lives_ok($$
  insert into public.fines (id, org_id, membership_id, alert_id, reason, amount_minor)
  values ('f9000000-0000-0000-0000-000000000001',
          '20000000-0000-0000-0000-000000000001',
          '40000000-0000-0000-0000-000000000002',
          'a9000000-0000-0000-0000-000000000001', 'cash_mismatch', 50000)
  on conflict (id) do update set amount_minor = excluded.amount_minor
$$, 'повтор отправки проходит');
select is((select count(*)::integer from public.fines), 1, 'повтор не создал дубль');
select is(
  (select created_by from public.fines),
  '10000000-0000-0000-0000-000000000001'::uuid, 'автора записал сервер'
);
select throws_ok($$
  insert into public.fines (org_id, membership_id, alert_id, reason, amount_minor)
  values ('20000000-0000-0000-0000-000000000001',
          '40000000-0000-0000-0000-000000000002',
          'a9000000-0000-0000-0000-000000000001', 'cash_mismatch', 50000)
$$, '23505', null, 'за одну тревогу второй раз не штрафуют');
select throws_ok($$
  insert into public.fines (org_id, membership_id, reason, amount_minor)
  values ('20000000-0000-0000-0000-000000000001',
          '40000000-0000-0000-0000-000000000001', 'late', 50000)
$$, '42501', null, 'владельца оштрафовать нельзя');
select throws_ok($$
  update public.fines set amount_minor = 90000
$$, 'P0001', 'fine_is_final', 'сумму задним числом не меняют');

-- Продавец.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000002", "role": "authenticated"}';
select is((select count(*)::integer from public.fines), 1, 'продавец видит свой штраф');
select throws_ok($$
  insert into public.fines (org_id, membership_id, reason, amount_minor)
  values ('20000000-0000-0000-0000-000000000001',
          '40000000-0000-0000-0000-000000000002', 'late', 1)
$$, '42501', null, 'продавец штрафы не назначает');
update public.fines set status = 'cancelled', cancelled_at = now();
select is((select status from public.fines), 'active', 'продавец не отменит свой штраф');

-- Владелец отменяет.
set local request.jwt.claims = '{"sub": "10000000-0000-0000-0000-000000000001", "role": "authenticated"}';
update public.fines set status = 'cancelled', cancelled_at = now();
select is(
  (select cancelled_by from public.fines),
  '10000000-0000-0000-0000-000000000001'::uuid, 'владелец отменил, сервер записал кто'
);

select * from finish();
rollback;
