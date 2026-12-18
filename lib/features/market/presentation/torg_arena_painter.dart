part of 'torg_arena.dart';

// Рисунок арены: кольца, места магазинов, лучи.

class _ArenaPainter extends CustomPainter {
  new(
    this.clock, {
    required this.cycle,
    required this.outer,
    required this.inner,
    required this.live,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final double cycle;
  final double outer;
  final double inner;
  final bool live;

  static const double _core = 46;
  static const _beamTurn = 3.25;

  /// Период пульса: 234 / 2,34 — ровно сто ударов за круг.
  static const _pulse = 2.34;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final seconds = clock.value * cycle;
    canvas.translate(center.dx, center.dy);
    _dashed(
      canvas,
      outer,
      seconds / 26,
      OrdoColors.torgSignal.withValues(alpha: 0.28),
    );
    _dashed(
      canvas,
      inner,
      -seconds / 18,
      OrdoColors.surface.withValues(alpha: 0.14),
    );
    if (live) _beam(canvas, seconds);
    _glow(canvas, seconds);
  }

  /// Пунктир крутится вместе с магазинами: видно, что круг живой.
  void _dashed(Canvas canvas, double radius, double turn, Color color) {
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final count = (2 * math.pi * radius / 8).round();
    final step = 2 * math.pi / count;
    final path = Path();
    for (var i = 0; i < count; i++) {
      path.addArc(rect, turn * 2 * math.pi + i * step, step / 2);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = color,
    );
  }

  void _beam(Canvas canvas, double seconds) {
    final rect = Rect.fromCircle(center: Offset.zero, radius: outer);
    const sweep = math.pi * 70 / 180;
    canvas
      ..save()
      ..rotate(seconds / _beamTurn * 2 * math.pi)
      ..drawArc(
        rect,
        0,
        sweep,
        true,
        Paint()
          ..shader = SweepGradient(
            endAngle: sweep,
            colors: [
              OrdoColors.torgSignal.withValues(alpha: 0),
              OrdoColors.torgSignal.withValues(alpha: 0.3),
              OrdoColors.torgSignal.withValues(alpha: 0),
            ],
            stops: const [0, 0.72, 1],
          ).createShader(rect),
      )
      ..restore();
  }

  /// Свечение товара дышит, от него расходятся две волны.
  void _glow(Canvas canvas, double seconds) {
    final beat = live
        ? (1 - math.cos(seconds / _pulse * 2 * math.pi)) / 2
        : 0.0;
    final radius = _core + 34 + 18 * beat;
    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            OrdoColors.torgSignal.withValues(alpha: 0.5 + 0.2 * beat),
            OrdoColors.torgSignal.withValues(alpha: 0),
          ],
          stops: const [0.5, 1],
        ).createShader(rect),
    );
    if (!live) return;
    for (final shift in const [0.0, 0.5]) {
      final t = (seconds / _pulse + shift) % 1;
      canvas.drawCircle(
        Offset.zero,
        _core * (0.4 + 1.2 * t),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = OrdoColors.torgSignal.withValues(alpha: 0.5 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(_ArenaPainter old) => old.live != live;
}
