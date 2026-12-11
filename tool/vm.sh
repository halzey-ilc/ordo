#!/usr/bin/env bash
# Запускает команду в папке проекта внутри Linux-виртуалки Colima.
# На Маке с macOS 13 Flutter 3.50 не работает нативно, поэтому Flutter,
# Supabase CLI и Docker живут в виртуалке (см. docs/adr/0004-mac-colima.md).
#
# Примеры:
#   tool/vm.sh flutter test
#   tool/vm.sh dart format lib test
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
export PATH="$HOME/.local/bin:$PATH"

# Виртуалка останавливается вместе с Маком: поднимаем, если спит.
colima status >/dev/null 2>&1 || colima start

cmd=$(printf '%q ' "$@")
exec colima ssh -- bash -lc \
  "export PATH=\$HOME/flutter/bin:\$HOME/.local/bin:\$PATH; cd $(printf '%q' "$root") && $cmd"
