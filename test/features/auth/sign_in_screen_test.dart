import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/data/auth_providers.dart';
import 'package:ordo/features/auth/domain/auth_repository.dart';
import 'package:ordo/features/auth/domain/phone_number.dart';
import 'package:ordo/features/auth/presentation/code_cells.dart';
import 'package:ordo/features/auth/presentation/sign_in_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

class _MockAuth extends Mock implements AuthRepository;

void main() {
  for (final reduced in [false, true]) {
    testWidgets(
      'клетки кода видны над кнопкой на небольшом телефоне, курсор в них '
      '(без анимаций: $reduced)',
      (tester) async {
        // Galaxy F12 с открытой клавиатурой.
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(360, 800)
          ..viewInsets = const FakeViewPadding(bottom: 336);
        addTearDown(tester.view.reset);
        final auth = _MockAuth();
        registerFallbackValue(
          (PhoneNumber.parse(
            '555123456',
          ) as Ok<PhoneNumber, PhoneNumberFailure>).value,
        );
        when(() => auth.requestCode(any()))
            .thenAnswer((_) async => const Ok(CodeChannel.whatsapp));
        when(() => auth.demoCode(any())).thenAnswer((_) async => null);
        when(() => auth.verifyCode(any(), any()))
            .thenAnswer((_) async => const Err(AuthInvalidCode()));
        await tester.pumpWidget(
          ProviderScope(
            overrides: [authRepositoryProvider.overrideWithValue(auth)],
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
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduced),
                child: child!,
              ),
              home: const SignInScreen(),
            ),
          ),
        );
        // Строки локализации загружаются асинхронно.
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), '555123456');
        await tester.tap(find.text('Получить код в WhatsApp'));
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        final cells = tester.getRect(find.byType(CodeCells));
        final button = tester.getRect(find.byType(OrdoButton));
        expect(cells.bottom, lessThanOrEqualTo(button.top));
        expect(cells.top, greaterThanOrEqualTo(0));

        // Печатаем, не касаясь клеток.
        tester.testTextInput.enterText('000000');
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        verify(() => auth.verifyCode(any(), '000000')).called(1);
      },
    );
  }
}
