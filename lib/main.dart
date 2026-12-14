import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/app.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/logging_setup.dart';
import 'package:ordo/core/platform/platform_files.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sync/sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupPlatformFiles();
  final env = AppEnv.fromDefines();
  setupLogging(verbose: env.isDev);
  Intl.defaultLocale = 'ru';

  // Первый кадр не ждёт базу и вход: на дешёвом телефоне это секунды
  // пустого экрана. Провайдеров заставке не нужно.
  // ignore: riverpod_lint/missing_provider_scope
  runApp(const _Splash());

  final config = env.backend;
  final backend = config == null
      ? null
      : await Backend.open(
          supabaseUrl: config.supabaseUrl,
          supabasePublishableKey: config.supabasePublishableKey,
          powerSyncUrl: config.powerSyncUrl,
        );

  runApp(
    ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(env),
        if (backend != null) ...[
          supabaseClientProvider.overrideWithValue(backend.supabase),
          powerSyncDatabaseProvider.overrideWithValue(backend.db),
        ],
      ],
      child: const OrdoApp(),
    ),
  );
}

/// Знак Ordo, пока открывается локальная база. Без текста: локализация
/// ещё не загружена.
class _Splash extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: OrdoColors.background,
      child: Center(child: OrdoMark(size: 64)),
    ),
  );
}
