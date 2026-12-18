#!/bin/bash
# Резервная копия облачной базы (docs/backup.md). Два файла pg_dump:
#   app.dump  — схемы public и private целиком (товары, продажи, долги...);
#   auth.dump — данные входа: auth.users, auth.identities, storage.objects.
#
#   tool/backup_db.sh            копия в ~/OrdoBackups/<дата>, хранит 14 последних
#   tool/backup_db.sh <папка>    копия в указанную папку
#
# Пароль базы — из .env.cloud (SUPABASE_DB_PASSWORD) или из окружения
# (так её запускает ночная копия в GitHub Actions).
set -euo pipefail
cd "$(dirname "$0")/.."

[ -f .env.cloud ] && . ./.env.cloud
: "${SUPABASE_DB_PASSWORD:?Нет SUPABASE_DB_PASSWORD}"
url="${ORDO_DB_URL:-postgresql://postgres.jrpgznflqsswerweamlp@aws-0-eu-central-1.pooler.supabase.com:5432/postgres?sslmode=require}"

out="${1:-$HOME/OrdoBackups/$(date +%Y-%m-%d)}"
mkdir -p "$out"

# pg_dump той же версии, что сервер: из контейнера локального Supabase или
# из образа postgres:17, если локального нет (GitHub Actions).
dump() {
  if docker ps --format '{{.Names}}' | grep -qx supabase_db_ordo; then
    PGPASSWORD="$SUPABASE_DB_PASSWORD" docker exec -i -e PGPASSWORD \
      supabase_db_ordo pg_dump "$url" "$@"
  else
    docker run --rm -i -e PGPASSWORD="$SUPABASE_DB_PASSWORD" postgres:17 \
      pg_dump "$url" "$@"
  fi
}

dump -Fc --no-owner --no-privileges -n public -n private > "$out/app.dump"
dump -Fc --data-only --no-owner --no-privileges \
  -t auth.users -t auth.identities -t storage.objects > "$out/auth.dump"

# Пустой файл — не копия: лучше упасть сейчас, чем узнать при восстановлении.
for f in app auth; do
  [ "$(wc -c < "$out/$f.dump")" -gt 1000 ] || { echo "$f.dump пустой" >&2; exit 1; }
done

if [ -z "${1:-}" ]; then
  ls -1d "$HOME"/OrdoBackups/20* | sort -r | tail -n +15 |
    while read -r old; do rm -rf "$old"; done
fi
du -sh "$out"
