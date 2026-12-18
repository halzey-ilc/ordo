#!/bin/bash
# Сборка APK на облачный сервер и выкладка в GitHub Releases (ADR 0018).
# Два файла: для 64-битных телефонов (почти все) и для старых 32-битных.
# Ссылка .../releases/latest/download/Ordo-demo.apk всегда ведёт на свежий.
set -euo pipefail
cd "$(dirname "$0")/.."

tool/vm.sh flutter build apk --release --split-per-abi \
  --target-platform android-arm,android-arm64 \
  --dart-define-from-file=env/cloud.json

out=build/app/outputs/flutter-apk
mkdir -p dist
cp "$out/app-arm64-v8a-release.apk" dist/Ordo-demo.apk
cp "$out/app-armeabi-v7a-release.apk" dist/Ordo-demo-32bit.apk
ls -lh dist/*.apk

[ "${1:-}" = "--publish" ] || exit 0
tag="demo-$(date +%Y-%m-%d-%H%M)"
gh release create "$tag" dist/Ordo-demo.apk dist/Ordo-demo-32bit.apk \
  --target main --latest \
  --title "Ordo — демо для Android ($(date +%d.%m.%Y))" \
  --notes-file docs/release-notes.md
