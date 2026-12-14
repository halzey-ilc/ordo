import 'dart:math';
import 'dart:ui';

/// Точка в здании: x — вдоль фасада, y — к входу, z — вверх.
typedef MallPoint = ({double x, double y, double z});

/// Откуда смотрим на здание: поворот, наклон и масштаб. Переводит точки
/// здания на экран и обратно (касание — место на этаже).
class MallCamera {
  const new({
    required this.center,
    required this.turn,
    required this.tilt,
    required this.scale,
    this.lift = 0,
  });

  /// Куда на экране попадает середина здания.
  final Offset center;

  /// Поворот вокруг вертикали, любые обороты.
  final double turn;

  /// 0 — прямо сверху, pi / 2 — сбоку.
  final double tilt;
  final double scale;

  /// Высота, которая стоит в центре экрана.
  final double lift;

  /// Расстояние до глаза: дальнее чуть меньше ближнего.
  static const double _eye = 1100;

  Offset project(MallPoint p) {
    final z = p.z - lift;
    final across = p.x * cos(turn) - p.y * sin(turn);
    final near = p.x * sin(turn) + p.y * cos(turn);
    final depth = near * sin(tilt) + z * cos(tilt);
    final k = scale / (1 - depth / _eye);
    return center + Offset(across * k, (near * cos(tilt) - z * sin(tilt)) * k);
  }

  /// Насколько точка близко к зрителю: дальние рисуем первыми.
  double nearness(double x, double y) => x * sin(turn) + y * cos(turn);

  /// Точка этажа на высоте [height] под касанием.
  Offset unproject(Offset screen, double height) {
    final z = height - lift;
    final u = (screen - center) / scale;
    final near =
        (u.dy * (1 - z * cos(tilt) / _eye) + z * sin(tilt)) /
        (cos(tilt) + u.dy * sin(tilt) / _eye);
    final across = u.dx * (1 - (near * sin(tilt) + z * cos(tilt)) / _eye);
    return Offset(
      across * cos(turn) + near * sin(turn),
      near * cos(turn) - across * sin(turn),
    );
  }
}

/// Размеры и расстановка мест на этаже. Середина этажа — ноль.
abstract final class MallPlan {
  static const double width = 272;
  static const double depth = 184;
  static const double slab = 7;
  static const double _gap = 8;
  static const double aisle = 34;

  static const Rect floor = Rect.fromLTWH(-width / 2, -depth / 2, width, depth);

  /// Мест в ряду: не меньше четырёх, чтобы пустой этаж был похож на этаж.
  static int columns(int shops) => max(4, (shops / 2).ceil());

  static Rect cell(int shops, int index) {
    final inRow = columns(shops);
    final w = (width - _gap * (inRow + 1)) / inRow;
    const h = (depth - aisle - _gap * 2) / 2;
    final row = index ~/ inRow;
    return Rect.fromLTWH(
      floor.left + _gap + (index % inRow) * (w + _gap),
      row == 0 ? floor.top + _gap : aisle / 2,
      w,
      h,
    );
  }

  /// Путь от входа по проходу до двери места.
  static List<Offset> route(Rect cell) => [
    Offset(0, floor.bottom),
    Offset.zero,
    Offset(cell.center.dx, 0),
    Offset(cell.center.dx, cell.center.dy > 0 ? cell.top : cell.bottom),
  ];
}
