import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Залп конфетти при сделке. Летит один раз и ничего не перехватывает:
/// кнопки под ним работают сразу, касса не ждёт.
class OrdoConfetti extends StatefulWidget {
  const new({this.origin = const Alignment(0, -0.5), super.key});

  /// Откуда вылетают частицы.
  final Alignment origin;

  @override
  State<OrdoConfetti> createState() => _OrdoConfettiState();
}

class _OrdoConfettiState extends State<OrdoConfetti>
    with SingleTickerProviderStateMixin {
  late final _flight = AnimationController(
    vsync: this,
    duration: OrdoMotion.celebrate,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || OrdoMotion.isReduced(context)) return;
    _started = true;
    _flight.forward();
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ConfettiPainter(_flight, widget.origin),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

class _Piece {
  new(math.Random random)
    : angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.5,
      speed = 0.45 + random.nextDouble() * 0.85,
      spin = (random.nextDouble() - 0.5) * 18,
      size = 5 + random.nextDouble() * 6,
      color = _colors[random.nextInt(_colors.length)],
      round = random.nextInt(4) == 0;

  static const List<Color> _colors = [
    OrdoColors.accent,
    OrdoColors.accentTop,
    OrdoColors.assistantMint,
    OrdoColors.torgSuccess,
    OrdoColors.onGraphite,
  ];

  final double angle;
  final double speed;
  final double spin;
  final double size;
  final Color color;
  final bool round;
}

class _ConfettiPainter extends CustomPainter {
  new(this.flight, this.origin) : super(repaint: flight);

  final Animation<double> flight;
  final Alignment origin;

  /// Один и тот же залп: в кадре ничего не создаём.
  static final List<_Piece> _pieces = () {
    final random = math.Random(7);
    return List.generate(72, (_) => _Piece(random), growable: false);
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final t = flight.value;
    if (t == 0 || t == 1) return;
    final from = origin.alongSize(size);
    final reach = size.shortestSide;
    // Бумага быстро теряет скорость, дальше её тянет вниз.
    final push = 1 - math.pow(1 - t, 3).toDouble();
    final fade = t < 0.7 ? 1.0 : (1 - t) / 0.3;
    final paint = Paint();
    for (final p in _pieces) {
      canvas
        ..save()
        ..translate(
          from.dx + math.cos(p.angle) * p.speed * reach * push,
          from.dy +
              math.sin(p.angle) * p.speed * reach * push +
              size.height * 0.75 * t * t,
        )
        ..rotate(p.spin * t);
      paint.color = p.color.withValues(alpha: fade);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        // Поворот вокруг своей оси: полоска то шире, то уже.
        final width = p.size * (0.35 + 0.65 * math.cos(p.spin * t * 1.7).abs());
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: width,
            height: p.size * 1.5,
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.flight != flight || old.origin != origin;
}
