-- Ошибки с телефонов (аудит 18.12.2026): упала касса у продавца — мы узнаём
-- сами, а не от владельца через неделю.
--
-- Приложение копит ошибки на телефоне и отправляет пачкой, когда есть сеть и
-- вход. Читать их может только команда Ordo (кабинет Supabase, роль
-- service_role): у таблицы нет ни одной политики для клиентов.

create table public.client_errors (
  id uuid primary key,
  user_id uuid not null default auth.uid() references auth.users (id)
    on delete cascade,
  happened_at timestamptz not null,
  received_at timestamptz not null default now(),
  level text not null,
  logger text not null,
  message text not null,
  error text,
  stack text,
  app_version text,
  platform text
);

alter table public.client_errors enable row level security;
revoke all on public.client_errors from anon, authenticated;

create index client_errors_received on public.client_errors (received_at desc);

-- Пачка ошибок с телефона. Повтор той же пачки после обрыва связи дублей не
-- создаёт: id ошибки выдал телефон. Поля обрезаются: одна ошибка в цикле
-- сборки экрана не должна забить базу мегабайтами.
create function public.report_client_errors(p jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := auth.uid();
  n integer;
begin
  if uid is null then
    raise exception 'Нужен вход' using errcode = '42501';
  end if;
  if jsonb_typeof(p) <> 'array' or jsonb_array_length(p) > 50 then
    raise exception 'bad_batch' using errcode = 'P0001';
  end if;
  insert into public.client_errors
    (id, user_id, happened_at, level, logger, message, error, stack,
     app_version, platform)
  select (e ->> 'id')::uuid, uid,
         coalesce((e ->> 'at')::timestamptz, now()),
         left(coalesce(e ->> 'level', 'SEVERE'), 16),
         left(coalesce(e ->> 'logger', ''), 64),
         left(coalesce(e ->> 'message', ''), 2000),
         left(e ->> 'error', 2000),
         left(e ->> 'stack', 8000),
         left(e ->> 'app_version', 32),
         left(e ->> 'platform', 32)
  from jsonb_array_elements(p) e
  on conflict (id) do nothing;
  get diagnostics n = row_count;
  return n;
end;
$$;

revoke execute on function public.report_client_errors(jsonb) from public, anon;
grant execute on function public.report_client_errors(jsonb) to authenticated;
