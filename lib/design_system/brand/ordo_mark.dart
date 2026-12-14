import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Знак Ordo: «две половины» — продавец и покупатель. Шафрановая и бирюзовая
/// дуги закручены друг к другу, как рога в шырдаке, и вместе дают букву «O».
///
/// Рисуется кодом, а не картинкой: остаётся чётким на любом экране и умеет
/// анимацию появления — обе половины прорисовываются одновременно.
/// Знак не меньше 16 px, поле вокруг не меньше четверти его ширины.
class OrdoMark extends StatefulWidget {
  const new({
    this.size = 48,
    this.ringColor = OrdoColors.primary,
    this.dotColor = OrdoColors.accent,
    this.animate = true,
    super.key,
  });

  /// На тёмном и бирюзовом фоне: вторая половина белая.
  const new onDark({this.size = 48, this.animate = true, super.key})
    : ringColor = OrdoColors.onGraphite,
      dotColor = OrdoColors.accent;

  final double size;

  /// Цвет второй половины (бирюза или белый).
  final Color ringColor;

  /// Цвет первой половины (шафран).
  final Color dotColor;

  /// Проиграть появление. `false` — сразу готовый знак.
  final bool animate;

  @override
  State<OrdoMark> createState() => _OrdoMarkState();
}

class _OrdoMarkState extends State<OrdoMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: OrdoMotion.slow,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final skip = !widget.animate || OrdoMotion.isReduced(context);
    if (skip) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: OrdoMarkPainter(
            progress: _controller,
            ringColor: widget.ringColor,
            dotColor: widget.dotColor,
          ),
        ),
      ),
    );
  }
}

/// Рисует знак в поле 60 × 60. [progress] от 0 до 1 — доля прорисовки.
class OrdoMarkPainter extends CustomPainter {
  new({required this.progress, required this.ringColor, required this.dotColor})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color ringColor;
  final Color dotColor;

  /// Толщина линии в поле 60 × 60.
  static const double stroke = 8;

  static const double _outer = 23;
  static const double _curl = 8.7;
  static const Offset _center = Offset(30, 30);

  /// Первая половина: снизу слева наверх и завиток внутрь. Половины не
  /// касаются: знак читается и в один цвет, и на иконке в 24 px.
  ///
  /// Те же числа — в `tool/build_brand.py`, он рисует иконки приложения.
  static final Path first = Path()
    ..addArc(
      Rect.fromCircle(center: _center, radius: _outer),
      _radians(158),
      _radians(112),
    )
    ..arcTo(
      Rect.fromCircle(
        center: _center.translate(0, _curl - _outer),
        radius: _curl,
      ),
      _radians(-90),
      _radians(175),
      false,
    );

  /// Вторая половина: первая, повёрнутая на пол-оборота.
  static final Path second = first.transform(
    (Matrix4.translationValues(_center.dx, _center.dy, 0)
          ..rotateZ(math.pi)
          ..translateByDouble(-_center.dx, -_center.dy, 0, 1))
        .storage,
  );

  static double _radians(double degrees) => degrees * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final t = OrdoMotion.curve.transform(progress.value.clamp(0.0, 1.0));
    if (t <= 0) return;
    final scale = size.shortestSide / 60;
    canvas
      ..save()
      ..scale(scale);
    void draw(Path path, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      if (t >= 1) {
        canvas.drawPath(path, paint);
        return;
      }
      for (final metric in path.computeMetrics()) {
        canvas.drawPath(metric.extractPath(0, metric.length * t), paint);
      }
    }

    draw(second, ringColor);
    draw(first, dotColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(OrdoMarkPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.dotColor != dotColor;
}
