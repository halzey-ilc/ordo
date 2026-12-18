#!/bin/bash
# Конец демо-входа (docs/sms.md): удаляет из облака функции демо-кода и
# собирает приложение без подсказки кода. Запускать после настройки SMS.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ "${1:-}" != "--yes" ]; then
  cat >&2 <<'MSG'
Сначала в кабинете Supabase:
  1. Authentication -> Sign In / Providers -> Phone: выбрать провайдера SMS
     и вписать его ключи;
  2. Authentication -> Hooks: выключить «Send SMS».
Проверьте вход на своём номере, потом: tool/demo_off.sh --yes
MSG
  exit 1
fi

. ./.env.cloud
db="postgresql://postgres.jrpgznflqsswerweamlp@aws-0-eu-central-1.pooler.supabase.com:5432/postgres?sslmode=require"
PGPASSWORD="$SUPABASE_DB_PASSWORD" docker exec -i -e PGPASSWORD supabase_db_ordo \
  psql "$db" -X -q -v ON_ERROR_STOP=1 < supabase/demo/demo_off.sql

python3 - <<'PY'
import json
p = 'env/cloud.json'
env = json.load(open(p))
env['AUTH_DEMO'] = False
json.dump(env, open(p, 'w'), indent=2, ensure_ascii=False)
open(p, 'a').write('\n')
PY

echo "Демо-вход выключен. Соберите и выложите сайт и APK:"
echo "  tool/publish_web.sh && tool/publish_apk.sh --publish"
