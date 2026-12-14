import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, {VoidCallback? onMarket}) =>
      tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: buildOrdoTheme(),
            locale: const Locale('ru'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: LoadingScreen(onMarket: onMarket),
          ),
        ),
      );

  testWidgets('сервер молчит — экран отпускает в Маркет', (tester) async {
    var opened = 0;
    await pump(tester, onMarket: () => opened++);
    expect(find.text('Загружаем данные'), findsOneWidget);
    expect(find.text('Открыть Маркет'), findsNothing);

    await tester.pump(LoadingScreen.patience);
    expect(find.text('Сервер пока не отвечает'), findsOneWidget);
    expect(find.text('Выйти'), findsOneWidget);
    await tester.tap(find.text('Открыть Маркет'));
    await tester.pumpAndSettle();
    expect(opened, 1);
  });

  testWidgets('до входа выходить некуда — просто загрузка', (tester) async {
    await pump(tester);
    await tester.pump(LoadingScreen.patience);
    expect(find.text('Загружаем данные'), findsOneWidget);
    expect(find.text('Выйти'), findsNothing);
  });
}
