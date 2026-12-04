# 0001. Стек и базовые решения Фазы 0

Дата: 2026-12-05. Статус: принято.

## Решения

- **Flutter 3.50 / Dart 3.14.** С Flutter 3.47 Material и Cupertino вынесены из
  фреймворка в пакеты `material_ui` и `cupertino_ui` (издатель flutter.dev).
  Импортируем их вместо `package:flutter/material.dart`; локализации Material и
  Cupertino тоже берутся из этих пакетов.
- **Логирование: `logging`, а не `logger`.** Официальный пакет команды Dart;
  PowerSync пишет через него же, поэтому один поток логов на всё приложение.
  Код пишет в `Logger('<имя>')`, вывод настраивается в `app/logging_setup.dart`.
- **Шрифты вшиваем файлами**, без `google_fonts`: тот загружает шрифты из сети,
  а приложению нужен офлайн и быстрый холодный старт.
- **Окружение через `--dart-define-from-file=env/<имя>.json`.** Без флага —
  dev; неизвестное значение роняет запуск.
- **Линтер: `very_good_analysis` + `riverpod_lint`** (плагин анализатора, без
  `custom_lint`). `flutter analyze` падает на любом замечании, включая info.
  Отключено только `public_member_api_docs`: документацию требуем в domain и
  core, а не для каждого виджета.
- **Сгенерированный код коммитим.**
- **Локальный Docker — Docker Engine внутри WSL** (Ubuntu 24.04), а не Docker
  Desktop: установщик Docker Desktop на машине разработчика не запускается.
  Supabase CLI для локальной базы запускаем тоже из WSL.
