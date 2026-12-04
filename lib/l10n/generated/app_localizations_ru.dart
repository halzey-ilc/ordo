// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Ordo';

  @override
  String get placeholderMessage =>
      'Фундамент готов. Экраны появятся на следующих шагах.';

  @override
  String placeholderEnvironment(String environment) {
    return 'Окружение: $environment';
  }
}
