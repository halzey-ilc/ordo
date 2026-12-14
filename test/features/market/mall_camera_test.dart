import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/market/presentation/mall_camera.dart';

void main() {
  test('касание попадает в ту же точку этажа при любом повороте', () {
    for (var turn = -7.0; turn < 7; turn += 0.37) {
      for (final tilt in [0.45, 0.9, 1.25]) {
        final camera = MallCamera(
          center: const Offset(180, 240),
          turn: turn,
          tilt: tilt,
          scale: 1.1,
          lift: 60,
        );
        const spot = Offset(-84, 61);
        final screen = camera.project((x: spot.dx, y: spot.dy, z: 92));
        final back = camera.unproject(screen, 92);
        expect((back - spot).distance, lessThan(0.01));
      }
    }
  });

  test('полный оборот возвращает ту же картинку', () {
    MallCamera at(double turn) =>
        MallCamera(center: Offset.zero, turn: turn, tilt: 1, scale: 1);
    const point = (x: 50.0, y: -20.0, z: 10.0);
    expect(
      (at(0.3).project(point) - at(0.3 + 2 * pi).project(point)).distance,
      lessThan(0.001),
    );
  });

  test('места не пересекаются и лежат внутри этажа', () {
    for (final shops in [0, 3, 8, 13]) {
      final cells = [
        for (var i = 0; i < MallPlan.columns(shops) * 2; i++)
          MallPlan.cell(shops, i),
      ];
      for (final (i, a) in cells.indexed) {
        expect(MallPlan.floor.contains(a.topLeft), isTrue);
        expect(MallPlan.floor.contains(a.bottomRight), isTrue);
        for (final b in cells.skip(i + 1)) {
          expect(a.overlaps(b), isFalse);
        }
      }
    }
  });
}
