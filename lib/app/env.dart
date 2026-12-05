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

/// Адреса сервера. Publishable-ключ Supabase публичный по замыслу: права
/// задают RLS и правила синхронизации, а не секретность ключа.
final class BackendConfig {
  const new({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
    required this.powerSyncUrl,
  });

  /// Все три значения обязательны: половина настроек хуже, чем ни одной,
  /// потому что ошибка всплывёт не при запуске, а при первой синхронизации.
  static BackendConfig? fromValues({
    required String supabaseUrl,
    required String supabasePublishableKey,
    required String powerSyncUrl,
  }) {
    final values = [supabaseUrl, supabasePublishableKey, powerSyncUrl];
    if (values.every((v) => v.isEmpty)) return null;
    if (values.any((v) => v.isEmpty)) {
      throw ArgumentError(
        'Нужны все три: SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, POWERSYNC_URL',
      );
    }
    return BackendConfig(
      supabaseUrl: supabaseUrl,
      supabasePublishableKey: supabasePublishableKey,
      powerSyncUrl: powerSyncUrl,
    );
  }

  final String supabaseUrl;
  final String supabasePublishableKey;
  final String powerSyncUrl;
}

/// Конфигурация окружения. Секреты сюда не попадают: только то, что можно
/// безопасно положить в сборку.
final class AppEnv {
  const new({required this.environment, this.backend});

  /// Читает значения, вшитые при сборке. Без `--dart-define` получаем dev
  /// без сервера, чтобы `flutter run` и тесты работали без лишних флагов.
  factory fromDefines() => AppEnv(
    environment: AppEnvironment.parse(
      const String.fromEnvironment('ORDO_ENV', defaultValue: 'dev'),
    ),
    backend: BackendConfig.fromValues(
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: const String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
      ),
      powerSyncUrl: const String.fromEnvironment('POWERSYNC_URL'),
    ),
  );

  final AppEnvironment environment;

  /// `null` — сборка без сервера: показываем только заглушку и витрину.
  final BackendConfig? backend;

  bool get isDev => environment == AppEnvironment.dev;
}

/// Переопределяется в `main` значением, прочитанным при старте.
@Riverpod(keepAlive: true)
AppEnv appEnv(Ref ref) => AppEnv.fromDefines();
