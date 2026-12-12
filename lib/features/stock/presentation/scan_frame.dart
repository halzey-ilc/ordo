import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';

/// Прицел сканера: четыре уголка и бегущая линия. Линия показывает, что
/// камера ищет; на паузе и при «уменьшить движение» стоит на месте.
class ScanFrame extends StatefulWidget {
  const new({required this.size, this.paused = false, super.key});

  final Size size;
  final bool paused;

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame>
    with SingleTickerProviderStateMixin {
  late final _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
    value: 0.5,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ScanFrame old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (widget.paused || OrdoMotion.isReduced(context)) {
      _line.stop();
    } else if (!_line.isAnimating) {
      _line.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(size: widget.size, painter: _FramePainter(_line)),
  );
}

class _FramePainter extends CustomPainter {
  new(this.line) : super(repaint: line);

  final Animation<double> line;

  static const double _corner = 28;
  static const double _radius = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final corners = Paint()
      ..color = OrdoColors.accentTop
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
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
      (0.0, 0.0, 1.0, 1.0),
      (size.width, 0.0, -1.0, 1.0),
      (0.0, size.height, 1.0, -1.0),
      (size.width, size.height, -1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(dx, dy)
        ..scale(sx, sy)
        ..drawPath(corner, corners)
        ..restore();
    }
    final y = size.height * (0.12 + 0.76 * line.value);
    final from = Offset(14, y);
    final to = Offset(size.width - 14, y);
    canvas
      // Свечение вокруг луча.
      ..drawLine(
        from,
        to,
        Paint()
          ..color = OrdoColors.accent.withValues(alpha: 0.6)
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawLine(
        from,
        to,
        Paint()
          ..color = OrdoColors.accentTop
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.line != line;
}
