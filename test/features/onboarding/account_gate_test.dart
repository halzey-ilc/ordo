import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

class _Auth extends Mock implements AuthRepository;

class _Onboarding extends Mock implements OnboardingRepository;

class _Profiles extends Mock implements ProfileRepository;

void main() {
  late _Auth auth;
  late _Profiles profiles;
  late StreamController<AuthUser?> users;
  late StreamController<SessionStatus> statuses;
  final answers = <bool>[];

  setUp(() {
    auth = _Auth();
    profiles = _Profiles();
    users = StreamController.broadcast();
    statuses = StreamController.broadcast();
    answers.clear();
    when(() => auth.currentUser).thenReturn(null);
    when(auth.watchUser).thenAnswer((_) => users.stream);
    when(
      () => profiles.update(
        name: any(named: 'name'),
        kind: any(named: 'kind'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await users.close();
    await statuses.close();
  });

  Future<void> pump(WidgetTester tester, {String? name}) async {
    final onboarding = _Onboarding();
    when(onboarding.watchStatus).thenAnswer((_) => statuses.stream);
    when(profiles.watchMine)
        .thenAnswer((_) => Stream.value(Profile(id: 'me', name: name)));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          onboardingRepositoryProvider.overrideWithValue(onboarding),
          profileRepositoryProvider.overrideWithValue(profiles),
        ],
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
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () async => answers.add(
                  await requireAccount(context, ref, AccountReason.book),
                ),
                child: const Text('Забронировать'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester, SessionStatus status) async {
    const user = AuthUser(id: 'me', phone: '996555000006');
    when(() => auth.currentUser).thenReturn(user);
    users.add(user);
    statuses.add(status);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('гость: вход с поводом, после него дело продолжается', (
    tester,
  ) async {
    await pump(tester, name: 'Айгуль');
    await tester.tap(find.text('Забронировать'));
    await tester.pumpAndSettle();
    expect(find.text('Чтобы забронировать'), findsOneWidget);
    expect(answers, isEmpty);

    await signIn(tester, SessionStatus.needsShop);
    expect(answers, [true]);
    verify(() => profiles.update(kind: AccountKind.buyer)).called(1);
  });

  testWidgets('без имени: спрашиваем только его, роль не предлагаем', (
    tester,
  ) async {
    await pump(tester);
    await tester.tap(find.text('Забронировать'));
    await tester.pumpAndSettle();
    await signIn(tester, SessionStatus.needsShop);
    expect(find.text('Как вас зовут?'), findsOneWidget);
    expect(answers, isEmpty);

    await tester.enterText(find.byType(EditableText), 'Айгуль');
    await tester.pump();
    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(answers, [true]);
    verify(() => profiles.update(name: 'Айгуль')).called(1);
  });

  testWidgets('передумал — дело отменяется', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Забронировать'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(OrdoIcons.close));
    await tester.pumpAndSettle();
    expect(answers, [false]);
    expect(find.text('Забронировать'), findsOneWidget);
  });

  testWidgets('вошедшего не спрашиваем', (tester) async {
    when(() => auth.currentUser).thenReturn(const AuthUser(id: 'me'));
    await pump(tester);
    await tester.tap(find.text('Забронировать'));
    await tester.pumpAndSettle();
    expect(answers, [true]);
  });
}
