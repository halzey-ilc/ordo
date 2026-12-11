# Ordo

Склад и касса для магазинов техники. Правила проекта: [CLAUDE.md](CLAUDE.md),
ТЗ: [docs/PRODUCT.md](docs/PRODUCT.md).

## Запуск

Сервер локально.

На Маке всё работает в Linux-виртуалке Colima (ADR 0004): Flutter, Supabase
CLI и Docker. Порты 54321 и 8080 видны на `127.0.0.1` Мака.

```sh
tool/powersync.sh setup   # один раз: ключ подписи JWT
tool/supabase.sh start
tool/supabase.sh db reset # схема и демо-данные
tool/powersync.sh up
tool/vm.sh flutter test   # любая команда в папке проекта внутри виртуалки
```

На Windows (Docker в WSL, ADR 0001 и 0003):

```powershell
.\tool\powersync.ps1 setup
.\tool\supabase.ps1 start
.\tool\supabase.ps1 db reset
.\tool\powersync.ps1 up
```

WSL останавливает Docker, когда в нём нет ни одного процесса: держите открытым
окно `wsl -d Ubuntu-24.04`, пока работаете.

Телефон по USB достаёт сервер через `adb reverse`:

```powershell
adb reverse tcp:54321 tcp:54321
adb reverse tcp:8080 tcp:8080
flutter run --dart-define-from-file=env/dev.json
```

Вход: номер `0555 000 001` (владелец) или `0555 000 002` (продавец, точка ЦУМ),
код `123456`. Это тестовые номера из `supabase/seed.sql`, SMS не отправляются.
Номера `0555 000 004`–`006` свободны: с ними можно зарегистрировать новый
магазин или войти по коду приглашения (владелец: «Команда» в каталоге).

Без адресов сервера (`flutter run` без `--dart-define-from-file`) приложение
открывает заглушку и витрину компонентов.

Сборка prod: `--dart-define-from-file=env/prod.json`. В `env/*.json` лежат
только несекретные значения; ключи хранятся в `.env` и в репозиторий не попадают.

## Кодогенерация

После изменения провайдеров (`@riverpod`) или моделей:

```sh
dart run build_runner build
```

Сгенерированные файлы (`*.g.dart`, `lib/l10n/generated/`) коммитим, чтобы
проект собирался сразу после клонирования.

## Проверки перед коммитом

```sh
dart format lib test
flutter analyze
flutter test
```
