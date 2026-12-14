-- Новый проект Supabase: выполнить один раз ДО миграций.
--
-- Миграции написаны под права, которые раньше выдавались по умолчанию, и
-- сами закрывают лишнее (revoke, RLS). Новые проекты этих прав не дают, и
-- приложение получило бы «permission denied». Делаем как на локальном сервере.
grant usage on schema public to postgres, anon, authenticated, service_role;
alter default privileges for role postgres in schema public
  grant all on tables to anon, authenticated, service_role;
alter default privileges for role postgres in schema public
  grant all on sequences to anon, authenticated, service_role;
alter default privileges for role postgres in schema public
  grant all on functions to anon, authenticated, service_role;
