# Запускает Supabase CLI внутри WSL в папке проекта.
# Docker и Supabase CLI установлены в WSL (Ubuntu-24.04), см. docs/adr/0001-stack.md.
#
# Примеры:
#   .\tool\supabase.ps1 start
#   .\tool\supabase.ps1 db reset
#   .\tool\supabase.ps1 test db
#   .\tool\supabase.ps1 stop

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$wslPath = (wsl -d Ubuntu-24.04 -- wslpath -a ($projectRoot -replace '\\', '/')).Trim()
wsl -d Ubuntu-24.04 --cd $wslPath -- supabase @args
exit $LASTEXITCODE
