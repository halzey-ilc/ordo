#!/bin/bash
# Выкладка правил синхронизации в облачный PowerSync одной командой (ADR 0018).
#
# Нужно в .env.cloud (вне git):
#   PS_ADMIN_TOKEN=...   личный токен: кабинет PowerSync -> Account -> Access Tokens
# Номер экземпляра не секрет, он ниже.
#
#   tool/powersync_deploy.sh            показать разницу и проверить (ничего не меняет)
#   tool/powersync_deploy.sh --apply    выложить
#
# Node на Маке нет: CLI запускается в контейнере node внутри виртуалки Colima.
set -euo pipefail
cd "$(dirname "$0")/.."

instance=6b1f635fcccfdb19994fc1d7
cli=powersync@0.9

. ./.env.cloud
: "${PS_ADMIN_TOKEN:?Нет PS_ADMIN_TOKEN в .env.cloud}"

mode=--dry-run
[ "${1:-}" = "--apply" ] && mode=

# Токен передаётся через окружение контейнера, в командной строке его нет.
PS_ADMIN_TOKEN="$PS_ADMIN_TOKEN" exec docker run --rm \
  -e PS_ADMIN_TOKEN -v "$PWD/powersync/config:/config:ro" \
  node:22-alpine npx --yes "$cli" deploy sync-config \
  --directory=/config --instance-id="$instance" $mode
