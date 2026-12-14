import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Знак помощника: те же две половины, что в знаке Ordo, а между ними —
/// искра. Рисуется на тёмном фоне помощника; для светлого —
/// `OrdoAiMark.onLight`.
///
/// Половины делают один оборот при появлении и замирают: вечная анимация на
/// главной тратила бы батарею весь рабочий день.
class OrdoAiMark extends StatefulWidget {
  const new({this.size = 28, super.key}) : ink = OrdoColors.onGraphite;

  const new onLight({this.size = 28, super.key}) : ink = OrdoColors.primary;

  final double size;

  /// Цвет искры и второй половины.
  final Color ink;

  @override
  State<OrdoAiMark> createState() => _OrdoAiMarkState();
}

class _OrdoAiMarkState extends State<OrdoAiMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OrdoMotion.isReduced(context)) {
      _turn.value = 1;
    } else if (_turn.isDismissed) {
      _turn.forward();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _MarkPainter(
          CurvedAnimation(parent: _turn, curve: OrdoMotion.curve),
          widget.ink,
        ),
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  new(this.turn, this.ink) : super(repaint: turn);

  final Animation<double> turn;
  final Color ink;

  /// Доли поля 60 × 60, как в `tool/build_brand.py`.
  static const double _radius = 24;
  static const double _start = 160 * math.pi / 180;
  static const double _sweep = 115 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.shortestSide / 60);
    final ring = Rect.fromCircle(center: const Offset(30, 30), radius: _radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.6;
    final start = _start + turn.value * 2 * math.pi;
    canvas
      ..drawArc(ring, start + math.pi, _sweep, false, line..color = ink)
      ..drawArc(ring, start, _sweep, false, line..color = OrdoColors.accent);
    // Искра раскрывается вместе с оборотом.
    final s = 0.6 + 0.4 * turn.value;
    _spark(canvas, const Offset(28, 32), 15.5 * s, ink);
    _spark(canvas, const Offset(42.5, 16.5), 6.5 * s, OrdoColors.accent);
    canvas.restore();
  }

  /// Четырёхлучевая искра с вогнутыми сторонами.
  void _spark(Canvas canvas, Offset c, double r, Color color) {
    const waist = 0.16;
    final path = Path()..moveTo(c.dx, c.dy - r);
    for (final (x, y) in const [(1, 0), (0, 1), (-1, 0), (0, -1)]) {
      // Точка перегиба — между прошлым лучом и следующим.
      final (px, py) = (y, -x);
      path.quadraticBezierTo(
        c.dx + (x + px) * r * waist,
        c.dy + (y + py) * r * waist,
        c.dx + x * r,
        c.dy + y * r,
      );
    }
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.turn != turn || old.ink != ink;
}
