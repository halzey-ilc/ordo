import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Знак Ordo: кольцо с точкой в центре.
///
/// Рисуется кодом, а не картинкой: остаётся чётким на любом экране, весит
/// ноль байт и умеет анимацию появления — кольцо прорисовывается по кругу,
/// затем «выпрыгивает» точка.
///
/// На светлом фоне знак целиком графитовый: лимонная точка там почти не
/// видна. Для тёмного фона есть [OrdoMark.onDark] с лимонной точкой.
class OrdoMark extends StatefulWidget {
  const new({
    this.size = 48,
    this.ringColor = OrdoColors.graphite,
    this.dotColor = OrdoColors.graphite,
    this.animate = true,
    super.key,
  });

  const new onDark({this.size = 48, this.animate = true, super.key})
    : ringColor = OrdoColors.onGraphite,
      dotColor = OrdoColors.lime;

  final double size;
  final Color ringColor;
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

/// Рисует знак. [progress] от 0 до 1: первые 60 % — кольцо, затем точка.
class OrdoMarkPainter extends CustomPainter {
  new({required this.progress, required this.ringColor, required this.dotColor})
    : super(repaint: progress);

  final Animation<double> progress;
  final Color ringColor;
  final Color dotColor;

  /// Толщина кольца относительно размера знака.
  static const double strokeRatio = 0.16;

  /// Радиус точки относительно размера знака.
  static const double dotRatio = 0.13;

  static const double _ringShare = 0.6;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final side = size.shortestSide;
    final center = size.center(Offset.zero);
    final stroke = side * strokeRatio;
    final radius = (side - stroke) / 2;

    final ringT = OrdoMotion.curve.transform((t / _ringShare).clamp(0.0, 1.0));
    if (ringT > 0) {
      final paint = Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * ringT,
        false,
        paint,
      );
    }

    final dotT = OrdoMotion.curve.transform(
      ((t - _ringShare) / (1 - _ringShare)).clamp(0.0, 1.0),
    );
    if (dotT > 0) {
      canvas.drawCircle(
        center,
        side * dotRatio * dotT,
        Paint()..color = dotColor,
      );
    }
  }

  @override
  bool shouldRepaint(OrdoMarkPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ringColor != ringColor ||
      oldDelegate.dotColor != dotColor;
}
