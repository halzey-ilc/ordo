import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/design_system/widgets/bubble_simulation.dart';

void main() {
  const size = Size(390, 420);

  BubbleSimulation create() => BubbleSimulation(count: 6, size: size)
    ..setShares(const [0.48, 0.24, 0.15, 0.06, 0.04, 0.03])
    ..settle();

  void expectTidy(BubbleSimulation simulation) {
    final bodies = simulation.bodies;
    for (var i = 0; i < bodies.length; i++) {
      final a = bodies[i];
      expect(a.position.isFinite, isTrue);
      expect(a.position.dx - a.radius, greaterThanOrEqualTo(-0.5));
      expect(a.position.dx + a.radius, lessThanOrEqualTo(size.width + 0.5));
      expect(a.position.dy - a.radius, greaterThanOrEqualTo(-0.5));
      expect(a.position.dy + a.radius, lessThanOrEqualTo(size.height + 0.5));
      for (var j = i + 1; j < bodies.length; j++) {
        final b = bodies[j];
        final gap = (a.position - b.position).distance - a.radius - b.radius;
        expect(gap, greaterThan(-3), reason: 'пузыри $i и $j наложились');
      }
    }
  }

  test('после раскладки пузыри внутри поля и не накладываются', () {
    expectTidy(create());
  });

  test('больше доля — больше пузырь, мелкий не меньше минимального', () {
    final radii = [for (final b in create().bodies) b.radius];
    expect(radii[0], greaterThan(radii[1]));
    expect(radii[1], greaterThan(radii[2]));
    expect(radii.last, closeTo(BubbleSimulation.minRadius, 0.5));
  });

  test('брошенный пузырь не улетает с поля', () {
    final simulation = create()..grab(0);
    for (var i = 0; i < 5; i++) {
      simulation
        ..drag(const Offset(60, -50))
        ..step();
    }
    simulation
      ..release()
      ..settle(600);
    expectTidy(simulation);
  });

  test('без касаний засыпает: кадры больше не нужны', () {
    final simulation = create();
    for (var i = 0; i < 60 * 20 && !simulation.isAsleep; i++) {
      simulation.step();
    }
    expect(simulation.isAsleep, isTrue);
    simulation.grab(1);
    expect(simulation.isAsleep, isFalse);
  });

  test('нет выручки — ровные пузыри без ошибок', () {
    final simulation = BubbleSimulation(count: 3, size: size)
      ..setShares(const [0, 0, 0])
      ..settle();
    expectTidy(simulation);
  });
}
