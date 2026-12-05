# Управляет локальным PowerSync (Docker в WSL), см. powersync/docker-compose.yaml.
# Supabase должен быть запущен раньше: PowerSync подключается к его сети.
#
# Примеры:
#   .\tool\powersync.ps1 setup   ключ подписи JWT для Supabase (один раз, затем
#                                .\tool\supabase.ps1 stop и start)
#   .\tool\powersync.ps1 up      запустить PowerSync
#   .\tool\powersync.ps1 logs    журнал сервиса
#   .\tool\powersync.ps1 down    остановить

param(
  [Parameter(Mandatory = $true)]
  [ValidateSet('setup', 'up', 'down', 'logs', 'ps')]
  [string]$Command
)

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$wslPath = (wsl -d Ubuntu-24.04 -- wslpath -a ($projectRoot -replace '\\', '/')).Trim()
$compose = @('docker', 'compose', '-f', 'powersync/docker-compose.yaml')

switch ($Command) {
  'setup' {
    # Supabase по умолчанию подписывает токены HS256, а PowerSync проверяет
    # подпись по JWKS. Ключ ES256 публикуется в JWKS автоматически.
    wsl -d Ubuntu-24.04 --cd $wslPath -- bash -c 'test -f supabase/signing_keys.json || { echo [] > supabase/signing_keys.json && supabase gen signing-key --algorithm ES256 --append; }'
  }
  'up' { wsl -d Ubuntu-24.04 --cd $wslPath -- @compose up -d }
  'down' { wsl -d Ubuntu-24.04 --cd $wslPath -- @compose down }
  'logs' { wsl -d Ubuntu-24.04 --cd $wslPath -- @compose logs --tail 200 powersync }
  'ps' { wsl -d Ubuntu-24.04 --cd $wslPath -- @compose ps }
}
exit $LASTEXITCODE
