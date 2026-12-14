import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';

/// Прицел сканера: четыре уголка и мягкий луч. Луч показывает, что камера
/// ищет; на паузе и при «уменьшить движение» стоит на месте. Код принят
/// ([hits] вырос) — уголки на миг смыкаются и зеленеют.
class ScanFrame extends StatefulWidget {
  const new({
    required this.size,
    this.paused = false,
    this.hits = 0,
    super.key,
  });

  final Size size;
  final bool paused;

  /// Сколько кодов уже принято.
  final int hits;

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame> with TickerProviderStateMixin {
  late final _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
    value: 0.25,
  );
  late final _hit = AnimationController(vsync: this, duration: OrdoMotion.slow);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ScanFrame old) {
    super.didUpdateWidget(old);
    _sync();
    if (widget.hits > old.hits && !OrdoMotion.isReduced(context)) {
      _hit.forward(from: 0);
    }
  }

  void _sync() {
    if (widget.paused || OrdoMotion.isReduced(context)) {
      _line.stop();
    } else if (!_line.isAnimating) {
      _line.repeat();
    }
  }

  @override
  void dispose() {
    _line.dispose();
    _hit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: widget.size, painter: _FramePainter(_line, _hit)),
  );
}

class _FramePainter extends CustomPainter {
  new(this.line, this.hit) : super(repaint: Listenable.merge([line, hit]));

  final Animation<double> line;
  final Animation<double> hit;

  static const double _corner = 30;
  static const double _radius = 16;
  static const double _glow = 26;

  /// Один раз на прицел: размытие в каждом кадре дорого дешёвому телефону,
  /// поэтому свечение — готовый градиент.
  Shader? _beam;
  double? _beamWidth;

  Shader _beamFor(double width) {
    if (_beamWidth == width) return _beam!;
    _beamWidth = width;
    return _beam = RadialGradient(
      colors: [
        OrdoColors.accentTop.withValues(alpha: 0.55),
        OrdoColors.accent.withValues(alpha: 0.16),
        OrdoColors.accent.withValues(alpha: 0),
      ],
      stops: const [0, 0.5, 1],
    ).createShader(const Rect.fromLTWH(-0.5, -0.5, 1, 1));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final pulse = sin(pi * hit.value);
    final inset = 7 * pulse;
    final corners = Paint()
      ..color = Color.lerp(
        OrdoColors.accentTop,
        OrdoColors.torgSuccess,
        min(1, pulse * 1.4),
      )!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 + pulse
      ..strokeCap = StrokeCap.round;
    final corner = Path()
      ..moveTo(0, _corner)
      ..lineTo(0, _radius)
      ..arcToPoint(
        const Offset(_radius, 0),
        radius: const Radius.circular(_radius),
      )
      ..lineTo(_corner, 0);
    for (final (dx, dy, sx, sy) in [
      (inset, inset, 1.0, 1.0),
      (size.width - inset, inset, -1.0, 1.0),
      (inset, size.height - inset, 1.0, -1.0),
      (size.width - inset, size.height - inset, -1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(dx, dy)
        ..scale(sx, sy)
        ..drawPath(corner, corners)
        ..restore();
    }
    // Синус: у краёв луч притормаживает, а не отскакивает.
    final y = size.height * (0.5 - 0.36 * cos(2 * pi * line.value));
    final width = size.width - 12;
    canvas
      ..save()
      ..translate(size.width / 2, y)
      ..scale(width, _glow)
      ..drawRect(
        const Rect.fromLTWH(-0.5, -0.5, 1, 1),
        Paint()..shader = _beamFor(width),
      )
      ..restore()
      ..drawLine(
        Offset(22, y),
        Offset(size.width - 22, y),
        Paint()
          ..color = OrdoColors.accentTop
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.line != line || old.hit != hit;
}
