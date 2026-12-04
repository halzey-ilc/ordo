import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/app/app.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/router.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/design_system/showcase/components_showcase_screen.dart';

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  AppEnvironment environment,
) async {
  final container = ProviderContainer(
    overrides: [
      appEnvProvider.overrideWithValue(AppEnv(environment: environment)),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const OrdoApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('приложение стартует на заглушке с русскими строками', (
    tester,
  ) async {
    await _pumpApp(tester, AppEnvironment.prod);

    expect(find.text('Ordo'), findsOneWidget);
    expect(
      find.text('Фундамент готов. Экраны появятся на следующих шагах.'),
      findsOneWidget,
    );
    expect(find.text('Окружение: prod'), findsOneWidget);
  });

  testWidgets('в dev витрина открывается с заглушки', (tester) async {
    await _pumpApp(tester, AppEnvironment.dev);

    await tester.tap(find.text('Витрина компонентов'));
    await tester.pumpAndSettle();

    expect(find.byType(ComponentsShowcaseScreen), findsOneWidget);
    expect(find.text('Компоненты'), findsOneWidget);
  });

  testWidgets('в prod нет ни кнопки, ни маршрута витрины', (tester) async {
    final container = await _pumpApp(tester, AppEnvironment.prod);

    expect(find.text('Витрина компонентов'), findsNothing);
    container.read(appRouterProvider).go(AppRoutes.devComponents);
    await tester.pumpAndSettle();
    expect(find.byType(ComponentsShowcaseScreen), findsNothing);
  });

  testWidgets('витрина проверяет IMEI через core', (tester) async {
    await _pumpApp(tester, AppEnvironment.dev);
    await tester.tap(find.text('Витрина компонентов'));
    await tester.pumpAndSettle();

    final field = find.byType(OrdoTextField);
    await tester.scrollUntilVisible(field, 200);
    await tester.enterText(field, '35209900176148');
    await tester.pump();
    expect(find.text('Нужно 15 цифр, сейчас 14'), findsOneWidget);

    await tester.enterText(field, '352099001761482');
    await tester.pump();
    expect(find.text('Номер с ошибкой: проверьте цифры'), findsOneWidget);

    await tester.enterText(field, '352099001761481');
    await tester.pump();
    expect(find.text('IMEI верный: 35-209900-****48-*'), findsOneWidget);
  });
}
