import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Знак помощника: маленькая сфера с искрой и бегущей дугой — та же, что
/// большая на его экране.
///
/// Дуга делает один оборот при появлении и замирает: вечная анимация на
/// главной тратила бы батарею весь рабочий день.
class OrdoAiMark extends StatefulWidget {
  const new({this.size = 28, super.key});

  final double size;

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
        ),
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  new(this.turn) : super(repaint: turn);

  final Animation<double> turn;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final core = Rect.fromCircle(center: c, radius: r * 0.74);
    canvas
      ..drawOval(
        core,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.35, -0.5),
            radius: 1.1,
            colors: [
              OrdoColors.assistantMint,
              OrdoColors.assistantDeep,
              OrdoColors.assistantTop,
            ],
            stops: [0, 0.55, 1],
          ).createShader(core),
      )
      ..drawArc(
        Rect.fromCircle(center: c, radius: r * 0.92),
        -math.pi * 0.9 + turn.value * 2 * math.pi,
        math.pi * 1.2,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = r * 0.1
          ..color = OrdoColors.assistantMint,
      );
    // Искра раскрывается вместе с дугой.
    final s = 0.6 + 0.4 * turn.value;
    _spark(canvas, c, r * 0.46 * s);
    _spark(canvas, c + Offset(r * 0.36, -r * 0.34), r * 0.16 * s);
  }

  /// Четырёхлучевая искра с вогнутыми сторонами.
  void _spark(Canvas canvas, Offset c, double r) {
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
    canvas.drawPath(path..close(), Paint()..color = OrdoColors.onGraphite);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.turn != turn;
}
