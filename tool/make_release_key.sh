#!/bin/bash
# Создаёт постоянный ключ подписи Android (ADR 0020). Запускает владелец, один
# раз, в своём терминале: пароль вводится с клавиатуры и нигде не печатается.
#
# Ключ ложится в ~/.ordo/ordo-release.jks, пароли — в android/key.properties
# (оба вне git). Сделайте копию обоих файлов в надёжное место: без ключа
# обновить приложение у людей будет нельзя, только удалить и поставить заново.
set -euo pipefail
cd "$(dirname "$0")/.."

dir="$HOME/.ordo"
jks="$dir/ordo-release.jks"
props=android/key.properties
[ -e "$jks" ] && { echo "Ключ уже есть: $jks. Второй не создаю." >&2; exit 1; }

read -rsp "Придумайте пароль ключа (не меньше 8 знаков): " ORDO_KEY_PASS; echo
read -rsp "Повторите пароль: " again; echo
[ "$ORDO_KEY_PASS" = "$again" ] || { echo "Пароли не совпали" >&2; exit 1; }
[ ${#ORDO_KEY_PASS} -ge 8 ] || { echo "Короче 8 знаков" >&2; exit 1; }

mkdir -p "$dir" && chmod 700 "$dir"
# Java на Маке нет: keytool запускаем в виртуалке, пароль — через stdin.
printf '%s\n' "$ORDO_KEY_PASS" | tool/vm.sh bash -c \
  'read -r P; export P; keytool -genkeypair -keystore "$0" -alias ordo \
     -keyalg RSA -keysize 4096 -validity 10000 \
     -storepass:env P -keypass:env P \
     -dname "CN=Ordo, O=Ordo, L=Bishkek, C=KG"' "$jks"
chmod 600 "$jks"

umask 077
cat > "$props" <<PROPS
storeFile=$jks
storePassword=$ORDO_KEY_PASS
keyAlias=ordo
keyPassword=$ORDO_KEY_PASS
PROPS

echo
echo "Готово. Ключ: $jks"
echo "Скопируйте его и $props в надёжное место (флешка, менеджер паролей)."
