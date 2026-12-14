import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/phone_frame.dart';
import 'package:ordo/app/router.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Тема собирается один раз: она не зависит от состояния.
final ThemeData _theme = buildOrdoTheme();

/// Корневой виджет.
class OrdoApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: ref.watch(appRouterProvider),
      theme: _theme,
      debugShowCheckedModeBanner: false,
      // Тёмные экраны (сканер, Торг) просят белые значки сверху. Без общего
      // правила они оставались белыми и на светлых экранах после них.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: OrdoColors.transparent,
        ),
        child: kIsWeb ? PhoneFrame(child: child!) : child!,
      ),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      // Пока только русский; кыргызский добавится вторым ARB-файлом.
      locale: const Locale('ru'),
      supportedLocales: AppLocalizations.supportedLocales,
      // С Flutter 3.47 строки Material и Cupertino живут в пакетах
      // material_ui и cupertino_ui, а не в flutter_localizations.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
