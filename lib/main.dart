import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/app.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/logging_setup.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final env = AppEnv.fromDefines();
  setupLogging(verbose: env.isDev);
  Intl.defaultLocale = 'ru';

  runApp(
    ProviderScope(
      overrides: [appEnvProvider.overrideWithValue(env)],
      child: const OrdoApp(),
    ),
  );
}
