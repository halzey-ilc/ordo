#!/usr/bin/env bash
# Supabase CLI в папке проекта, внутри виртуалки Colima.
#
# Примеры:
#   tool/supabase.sh start
#   tool/supabase.sh db reset
#   tool/supabase.sh test db
#   tool/supabase.sh stop
exec "$(dirname "$0")/vm.sh" supabase "$@"
