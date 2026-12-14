import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';

/// Живая сфера помощника: кольцо делений, две дуги и светящееся ядро.
///
/// Рисуется одним холстом без размытия фильтрами: на дешёвом телефоне
/// фильтры съедают кадры, радиальные переходы — нет.
class AssistantOrb extends StatefulWidget {
  const new({this.busy = false, super.key});

  /// Помощник занят: сфера вращается быстрее.
  final bool busy;

  @override
  State<AssistantOrb> createState() => _AssistantOrbState();
}

class _AssistantOrbState extends State<AssistantOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  Duration get _duration => Duration(seconds: widget.busy ? 14 : 40);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(AssistantOrb old) {
    super.didUpdateWidget(old);
    if (old.busy != widget.busy) _sync();
  }

  void _sync() {
    _controller.duration = _duration;
    if (OrdoMotion.isReduced(context)) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _OrbPainter(_controller, AssistantSkin.of(context)),
        isComplex: true,
      ),
    ),
  );
}

class _OrbPainter extends CustomPainter {
  new(this.progress, this.skin) : super(repaint: progress);

  final AssistantColors skin;

  final Animation<double> progress;

  static const _ticks = 90;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final turn = progress.value * 2 * math.pi;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            skin.deep.withValues(alpha: 0.42),
            skin.deep.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    stroke
      ..strokeWidth = 1.2
      ..color = skin.glow.withValues(alpha: 0.4);
    final ticks = Path();
    for (var i = 0; i < _ticks; i++) {
      final angle = turn + i * 2 * math.pi / _ticks;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final from = center + direction * (r * 0.9);
      final to = center + direction * (r * 0.955);
      ticks
        ..moveTo(from.dx, from.dy)
        ..lineTo(to.dx, to.dy);
    }
    canvas
      ..drawPath(ticks, stroke)
      ..drawArc(
        Rect.fromCircle(center: center, radius: r * 0.81),
        turn * 4,
        1.5,
        false,
        stroke
          ..strokeWidth = 2
          ..color = skin.glow,
      )
      ..drawArc(
        Rect.fromCircle(center: center, radius: r * 0.73),
        -turn * 3,
        0.8,
        false,
        stroke
          ..strokeWidth = 1.5
          ..color = skin.glow.withValues(alpha: 0.55),
      );

    final core = Rect.fromCircle(center: center, radius: r * 0.61);
    canvas
      ..save()
      ..clipPath(Path()..addOval(core))
      ..drawRect(core, Paint()..color = skin.base);
    void glow(double phase, double speed, Color color, double scale) {
      final angle = turn * speed + phase;
      final at =
          center + Offset(math.cos(angle), math.sin(angle * 1.3)) * r * 0.28;
      final rect = Rect.fromCircle(center: at, radius: r * scale);
      canvas.drawRect(
        core,
        Paint()
          ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
              .createShader(rect),
      );
    }

    glow(0.4, 5, skin.deep, 0.66);
    glow(2.6, 7, skin.glow, 0.5);
    glow(4.5, 4, skin.glow, 0.42);
    canvas
      ..drawRect(
        core,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -0.9),
            radius: 0.75,
            colors: [
              OrdoColors.onGraphite.withValues(alpha: 0.38),
              OrdoColors.onGraphite.withValues(alpha: 0),
            ],
          ).createShader(core),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_OrbPainter old) =>
      old.progress != progress || old.skin.glow != skin.glow;
}
