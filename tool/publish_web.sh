#!/bin/bash
# Сборка сайта и выкладка на GitHub Pages (ADR 0018).
# Ветка gh-pages — один снимок без истории: сборка весит десятки мегабайт,
# и хранить все прошлые в репозитории незачем.
set -euo pipefail
cd "$(dirname "$0")/.."

tool/vm.sh flutter build web --release --no-web-resources-cdn \
  --no-wasm-dry-run --base-href /ordo/ \
  --dart-define-from-file=env/cloud.json

site=$(mktemp -d)
trap 'rm -rf "$site"' EXIT
cp -R build/web/. "$site"
rm -f "$site/flutter.js.map"
# Без этого файла Pages пропускает папки, которые начинаются с «_».
touch "$site/.nojekyll"

remote=$(git remote get-url origin)
git -C "$site" init -q -b gh-pages
git -C "$site" config user.name "$(git config user.name)"
git -C "$site" config user.email "$(git config user.email)"
# Сборка больше мегабайта: с буфером по умолчанию GitHub рвёт отправку.
git -C "$site" config http.postBuffer 157286400
git -C "$site" add -A
git -C "$site" commit -qm "chore: publish web build $(git rev-parse --short HEAD)"
git -C "$site" push -qf "$remote" gh-pages
echo "Готово: страница обновится через минуту-две."
