import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/design_system/widgets/ordo_bar_reveal.dart';

void main() {
  late ValueNotifier<bool> collapsed;

  Widget app({bool reduced = false}) => MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: OrdoBarReveal(
        builder: (_, value, body) {
          collapsed = value;
          return body;
        },
        child: ListView.builder(
          itemCount: 100,
          itemBuilder: (_, i) => SizedBox(height: 80, child: Text('$i')),
        ),
      ),
    ),
  );

  testWidgets('вниз — прячется, вверх — сразу возвращается', (tester) async {
    await tester.pumpWidget(app());
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    expect(collapsed.value, isTrue);
    await tester.drag(find.byType(ListView), const Offset(0, 80));
    expect(collapsed.value, isFalse);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  testWidgets('остановились — панель возвращается сама', (tester) async {
    await tester.pumpWidget(app());
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    expect(collapsed.value, isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(collapsed.value, isFalse);
  });

  testWidgets('без анимаций панель на месте всегда', (tester) async {
    await tester.pumpWidget(app(reduced: true));
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    expect(collapsed.value, isFalse);
  });
}
