# Ordo

Склад и касса для магазинов техники. Правила проекта: [CLAUDE.md](CLAUDE.md),
ТЗ: [docs/PRODUCT.md](docs/PRODUCT.md).

## Запуск

Сервер локально (Docker в WSL, см. ADR 0001 и 0003):

```powershell
.	oolpowersync.ps1 setup   # один раз: ключ подписи JWT
.	oolsupabase.ps1 start
.	oolsupabase.ps1 db reset # схема и демо-данные
.	oolpowersync.ps1 up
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
