import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';

import 'helpers.dart';

void main() {
  group('OrdoButton', () {
    testWidgets('нажатие вызывает onPressed', (tester) async {
      var taps = 0;
      await pumpOrdo(
        tester,
        OrdoButton(label: 'Продать', onPressed: () => taps++),
      );
      await tester.tap(find.text('Продать'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('неактивная кнопка не реагирует и помечена для диктора', (
      tester,
    ) async {
      await pumpOrdo(tester, const OrdoButton(label: 'Нет', onPressed: null));
      await tester.tap(find.text('Нет'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byType(Pressable)),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
    });

    testWidgets('зона нажатия не меньше 48 px', (tester) async {
      await pumpOrdo(
        tester,
        OrdoButton(label: 'OK', onPressed: () {}, expand: false),
      );
      final size = tester.getSize(find.byType(Pressable));
      expect(size.height, greaterThanOrEqualTo(OrdoSizes.minTouchTarget));
      expect(size.width, greaterThanOrEqualTo(OrdoSizes.minTouchTarget));
    });

    testWidgets('при нажатии кнопка сжимается и возвращается', (tester) async {
      await pumpOrdo(tester, OrdoButton(label: 'Жми', onPressed: () {}));
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Жми')),
      );
      await tester.pumpAndSettle();
      final scale = tester.widget<AnimatedScale>(find.byType(AnimatedScale));
      expect(scale.scale, OrdoMotion.pressedScale);
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale,
        1.0,
      );
    });
  });

  testWidgets('OrdoChip переключает выбор', (tester) async {
    bool? received;
    await pumpOrdo(
      tester,
      OrdoChip(
        label: 'Новые',
        selected: false,
        onSelected: (v) => received = v,
      ),
    );
    await tester.tap(find.text('Новые'));
    expect(received, isTrue);
  });

  testWidgets('OrdoSegmentedControl сообщает выбранный вариант', (
    tester,
  ) async {
    int? received;
    await pumpOrdo(
      tester,
      SizedBox(
        width: 300,
        child: OrdoSegmentedControl<int>(
          selected: 1,
          onChanged: (v) => received = v,
          segments: const [
            OrdoSegment(value: 1, label: 'День'),
            OrdoSegment(value: 2, label: 'Неделя'),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Неделя'));
    expect(received, 2);
  });

  group('OrdoAmount', () {
    final amount = Money.major(67990, Currency.kgs);
    final formatted = amount.format();

    testWidgets('досчитывает до итоговой суммы', (tester) async {
      await pumpOrdo(tester, OrdoAmount(amount));
      await tester.pump(OrdoMotion.count ~/ 4);
      expect(find.text(formatted), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text(formatted), findsOneWidget);
    });

    testWidgets('при «уменьшить движение» сумма сразу итоговая', (
      tester,
    ) async {
      await pumpOrdo(tester, OrdoAmount(amount), reduceMotion: true);
      await tester.pump();
      expect(find.text(formatted), findsOneWidget);
    });

    testWidgets('диктор слышит только итоговую сумму', (tester) async {
      await pumpOrdo(tester, OrdoAmount(amount));
      await tester.pump(OrdoMotion.count ~/ 4);
      expect(find.bySemanticsLabel(formatted), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  testWidgets('OrdoTextField показывает ошибку', (tester) async {
    await pumpOrdo(
      tester,
      const SizedBox(
        width: 300,
        child: OrdoTextField(label: 'IMEI', errorText: 'Нужно 15 цифр'),
      ),
    );
    expect(find.text('IMEI'), findsOneWidget);
    expect(find.text('Нужно 15 цифр'), findsOneWidget);
  });

  group('OrdoMark', () {
    testWidgets('анимация появления доходит до конца', (tester) async {
      await pumpOrdo(tester, const OrdoMark());
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(OrdoMark),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as OrdoMarkPainter;
      expect(painter.progress.value, lessThan(1));
      await tester.pumpAndSettle();
      expect(painter.progress.value, 1);
    });

    testWidgets('при «уменьшить движение» знак сразу готов', (tester) async {
      await pumpOrdo(tester, const OrdoMark(), reduceMotion: true);
      final painter =
          tester
                  .widget<CustomPaint>(
                    find.descendant(
                      of: find.byType(OrdoMark),
                      matching: find.byType(CustomPaint),
                    ),
                  )
                  .painter!
              as OrdoMarkPainter;
      expect(painter.progress.value, 1);
    });
  });

  testWidgets('OrdoMotion.of обнуляет длительность при «уменьшить движение»', (
    tester,
  ) async {
    late Duration normal;
    late Duration reduced;
    await pumpOrdo(
      tester,
      Builder(
        builder: (context) {
          normal = OrdoMotion.of(context, OrdoMotion.base);
          return const SizedBox();
        },
      ),
    );
    await pumpOrdo(
      tester,
      Builder(
        builder: (context) {
          reduced = OrdoMotion.of(context, OrdoMotion.base);
          return const SizedBox();
        },
      ),
      reduceMotion: true,
    );
    expect(normal, OrdoMotion.base);
    expect(reduced, Duration.zero);
  });
}
