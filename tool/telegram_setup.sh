#!/bin/bash
# Подключает бота Ordo к облачной базе (ADR 0019). Один раз, после того как
# владелец создал бота в @BotFather и вписал токен в .env.cloud:
#   TELEGRAM_BOT_TOKEN=123456:ABC...
# Скрипт сам узнаёт имя бота и кладёт токен и имя в Vault. Токен не печатается
# и не попадает в командную строку процессов: только через окружение и stdin.
set -euo pipefail
export TELEGRAM_BOT_TOKEN
cd "$(dirname "$0")/.."

. ./.env.cloud
: "${TELEGRAM_BOT_TOKEN:?Нет TELEGRAM_BOT_TOKEN в .env.cloud}"
: "${SUPABASE_DB_PASSWORD:?Нет SUPABASE_DB_PASSWORD в .env.cloud}"

# Имя бота нужно для ссылки t.me/<имя>?start=<код>.
me=$(curl -sf --config - <<<"url = \"https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/getMe\"") \
  || { echo "Telegram не принял токен: проверьте его в @BotFather" >&2; exit 1; }
bot=$(python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["username"])' <<<"$me")

db="postgresql://postgres.jrpgznflqsswerweamlp@aws-0-eu-central-1.pooler.supabase.com:5432/postgres?sslmode=require"
PGPASSWORD="$SUPABASE_DB_PASSWORD" BOT="$bot" docker exec -i \
  -e PGPASSWORD -e TELEGRAM_BOT_TOKEN -e BOT supabase_db_ordo \
  psql "$db" -X -q -v ON_ERROR_STOP=1 <<'SQL'
\getenv token TELEGRAM_BOT_TOKEN
\getenv bot BOT
-- Заново: старые значения убираем, чтобы смена токена тоже работала.
delete from vault.secrets where name in ('telegram_bot_token', 'telegram_bot_username');
select vault.create_secret(:'token', 'telegram_bot_token');
select vault.create_secret(:'bot', 'telegram_bot_username');
-- Вебхук мешает getUpdates: снимаем на всякий случай.
select net.http_post(
  url := 'https://api.telegram.org/bot' || :'token' || '/deleteWebhook',
  body := '{}'::jsonb
);
SQL
echo "Готово: бот @$bot подключён. В Ordo: аккаунт -> «Отчёт в Telegram»."
