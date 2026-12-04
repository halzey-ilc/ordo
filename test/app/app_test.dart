import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/app/app.dart';
import 'package:ordo/app/env.dart';

void main() {
  testWidgets('приложение стартует на заглушке с русскими строками', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appEnvProvider.overrideWithValue(
            const AppEnv(environment: AppEnvironment.prod),
          ),
        ],
        child: const OrdoApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ordo'), findsOneWidget);
    expect(
      find.text('Фундамент готов. Экраны появятся на следующих шагах.'),
      findsOneWidget,
    );
    expect(find.text('Окружение: prod'), findsOneWidget);
  });
}
