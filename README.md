# Ordo

Склад и касса для магазинов техники. Правила проекта: [CLAUDE.md](CLAUDE.md),
ТЗ: [docs/PRODUCT.md](docs/PRODUCT.md).

## Запуск

```sh
flutter pub get
flutter run --dart-define-from-file=env/dev.json
```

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
