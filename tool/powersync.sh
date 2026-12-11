#!/usr/bin/env bash
# Локальный PowerSync, см. powersync/docker-compose.yaml. Supabase должен
# быть запущен раньше: PowerSync подключается к его сети.
#
# Примеры:
#   tool/powersync.sh setup   ключ подписи JWT для Supabase (один раз, затем
#                             tool/supabase.sh stop и start)
#   tool/powersync.sh up      запустить PowerSync
#   tool/powersync.sh logs    журнал сервиса
#   tool/powersync.sh down    остановить
set -euo pipefail

vm="$(dirname "$0")/vm.sh"
compose=(docker compose -f powersync/docker-compose.yaml)

case "${1:-}" in
  # Supabase по умолчанию подписывает токены HS256, а PowerSync проверяет
  # подпись по JWKS. Ключ ES256 публикуется в JWKS автоматически.
  setup)
    "$vm" bash -c 'test -f supabase/signing_keys.json || { echo [] > supabase/signing_keys.json && supabase gen signing-key --algorithm ES256 --append; }'
    ;;
  up) "$vm" "${compose[@]}" up -d ;;
  down) "$vm" "${compose[@]}" down ;;
  logs) "$vm" "${compose[@]}" logs --tail 200 powersync ;;
  ps) "$vm" "${compose[@]}" ps ;;
  *)
    echo "usage: tool/powersync.sh setup|up|down|logs|ps" >&2
    exit 2
    ;;
esac
