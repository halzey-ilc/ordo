import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void main() {
  const channel = 'dev.steenbakker.mobile_scanner/scanner';
  const problem = 'Камера недоступна. Введите код вручную';
  late int starts;

  Future<void> open(WidgetTester tester, {required int failures}) async {
    starts = 0;
    final messenger = tester.binding.defaultBinaryMessenger;
    for (final name in ['event', 'deviceOrientation']) {
      messenger.setMockMethodCallHandler(
        MethodChannel('$channel/$name'),
        (_) async => null,
      );
    }
    messenger.setMockMethodCallHandler(const MethodChannel('$channel/method'), (
      call,
    ) async {
      if (call.method == 'state') return 1;
      if (call.method != 'start') return null;
      if (++starts <= failures) {
        throw PlatformException(code: 'MOBILE_SCANNER_CAMERA_ERROR');
      }
      return {
        'textureId': 1,
        'handlesCropAndRotation': true,
        'naturalDeviceOrientation': 'PORTRAIT_UP',
        'sensorOrientation': 90,
        'numberOfCameras': 1,
        'currentTorchState': 0,
        'cameraDirection': 1,
        'size': {'width': 1080.0, 'height': 1920.0},
      };
    });
    await tester.pumpWidget(
      MaterialApp(
        theme: buildOrdoTheme(),
        locale: const Locale('ru'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: CodeScanner(onRead: (_) async {})),
      ),
    );
  }

  // Одним тестом: очередь камеры общая на приложение, а у каждого теста
  // свои часы.
  testWidgets('занятую камеру пробуем ещё раз, нет её — говорим прямо', (
    tester,
  ) async {
    await open(tester, failures: 1);
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(problem), findsNothing);
    }
    expect(starts, 2);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));

    await open(tester, failures: 99);
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(starts, 3);
    expect(find.text(problem), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
