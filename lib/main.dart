import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/app.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/logging_setup.dart';
import 'package:ordo/features/sync/sync.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Лицензия шрифта Inter (SIL OFL) — в списке лицензий приложения.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Inter',
    ], await rootBundle.loadString('assets/fonts/inter/OFL.txt'));
  });
  final env = AppEnv.fromDefines();
  setupLogging(verbose: env.isDev);
  Intl.defaultLocale = 'ru';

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
