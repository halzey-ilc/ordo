import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Знак Ordo: «две половины» — шафрановая и бирюзовая дуги, закрученные
/// друг в друга, как рога в шырдаке.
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
  static const double stroke = 7;

  /// Первая половина: снизу через левый край наверх и завиток внутрь.
  static final Path first = Path()
    ..moveTo(30, 54)
    ..cubicTo(14, 54, 6, 42, 6, 30)
    ..cubicTo(6, 18, 14, 6, 30, 6)
    ..cubicTo(39, 6, 45, 12, 45, 19)
    ..cubicTo(45, 26, 40, 30, 34, 30)
    ..cubicTo(28, 30, 26, 26, 26, 23);

  /// Вторая половина: зеркально, сверху через правый край вниз.
  static final Path second = Path()
    ..moveTo(30, 6)
    ..cubicTo(46, 6, 54, 18, 54, 30)
    ..cubicTo(54, 42, 46, 54, 30, 54)
    ..cubicTo(21, 54, 15, 48, 15, 41)
    ..cubicTo(15, 34, 20, 30, 26, 30)
    ..cubicTo(32, 30, 34, 34, 34, 37);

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
