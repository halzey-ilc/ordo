import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'env.g.dart';

/// Окружение сборки. Передаётся через `--dart-define-from-file=env/<имя>.json`.
enum AppEnvironment {
  dev,
  prod;

  /// Неизвестное значение роняет запуск сразу: тихо собрать prod
  /// с dev-настройками хуже, чем не собрать вовсе.
  static AppEnvironment parse(String raw) => AppEnvironment.values.firstWhere(
    (e) => e.name == raw,
    orElse: () => throw ArgumentError.value(raw, 'ORDO_ENV', _expected),
  );

  static String get _expected =>
      'Ожидается одно из: ${values.map((e) => e.name).join(', ')}';
}

/// Конфигурация окружения. Секреты сюда не попадают: только то, что можно
/// безопасно положить в сборку.
final class AppEnv {
  const new({required this.environment});

  /// Читает значения, вшитые при сборке. Без `--dart-define` получаем dev,
  /// чтобы `flutter run` работал без лишних флагов.
  factory fromDefines() => AppEnv(
    environment: AppEnvironment.parse(
      const String.fromEnvironment('ORDO_ENV', defaultValue: 'dev'),
    ),
  );

  final AppEnvironment environment;

  bool get isDev => environment == AppEnvironment.dev;
}

/// Переопределяется в `main` значением, прочитанным при старте.
@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => AppEnv.fromDefines();
