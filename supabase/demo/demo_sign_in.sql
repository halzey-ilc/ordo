-- Демо-вход: код виден прямо в приложении, SMS не отправляется.
--
-- Только для локального сервера. В облако не накатывать: с этими функциями
-- любой войдёт под любым номером. Поэтому файл лежит не в migrations.
-- После `db reset` применить ещё раз, иначе код отправить некому.

create table if not exists private.demo_codes (
  phone text primary key,
  code text not null,
  sent_at timestamptz not null default now()
);

-- Auth зовёт эту функцию вместо отправки SMS (config.jsonc, hook.send_sms).
create or replace function public.demo_send_sms(event jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  -- При смене номера новый номер лежит отдельно, телефон ещё пуст.
  v_phone text := coalesce(
    nullif(event -> 'sms' ->> 'phone', ''),
    nullif(event -> 'user' ->> 'new_phone', ''),
    event -> 'user' ->> 'phone'
  );
begin
  insert into private.demo_codes (phone, code)
  values (ltrim(v_phone, '+'), event -> 'sms' ->> 'otp')
  on conflict (phone) do update
    set code = excluded.code, sent_at = now();
  return '{}'::jsonb;
end;
$$;

revoke execute on function public.demo_send_sms(jsonb)
  from public, anon, authenticated;
grant execute on function public.demo_send_sms(jsonb) to supabase_auth_admin;

create or replace function public.demo_code(p_phone text)
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(
    (
      select c.code from private.demo_codes c
      where c.phone = ltrim(p_phone, '+')
        and c.sent_at > now() - interval '1 hour'
    ),
    -- Тестовые номера (config.jsonc, test_otp) идут мимо отправки.
    case when ltrim(p_phone, '+') ~ '^99655500000[1-6]$' then '123456' end
  );
$$;

grant execute on function public.demo_code(text) to anon, authenticated;
notify pgrst, 'reload schema';
