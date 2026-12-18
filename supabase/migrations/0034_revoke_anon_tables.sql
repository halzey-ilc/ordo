-- Второй замок (аудит 18.12.2026): гость не трогает таблицы напрямую.
--
-- Supabase по умолчанию даёт роли anon все права на таблицы public, и от
-- чужих глаз их закрывал только RLS. Одна ошибка в политике открыла бы
-- данные любому без входа. Гостю нужен только Маркет, а он работает через
-- функции market_* (security definer) — им прямой доступ к таблицам не нужен.

revoke all on all tables in schema public from anon;
revoke all on all sequences in schema public from anon;

-- И для таблиц, которые появятся в следующих миграциях.
alter default privileges in schema public revoke all on tables from anon;
alter default privileges in schema public revoke all on sequences from anon;
