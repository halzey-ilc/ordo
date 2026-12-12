import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Блик, который раз в три секунды пробегает по [child].
class OrdoShine extends StatefulWidget {
  const new({required this.active, required this.child, super.key});

  final bool active;
  final Widget child;

  @override
  State<OrdoShine> createState() => _OrdoShineState();
}

class _OrdoShineState extends State<OrdoShine>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(OrdoShine old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    if (!widget.active || OrdoMotion.isReduced(context)) {
      _move.stop();
    } else if (!_move.isAnimating) {
      _move.repeat();
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !widget.active
      ? widget.child
      : RepaintBoundary(
          child: CustomPaint(
            foregroundPainter: _ShinePainter(_move),
            child: widget.child,
          ),
        );
}

class _ShinePainter extends CustomPainter {
  const new(this.move) : super(repaint: move);

  final Animation<double> move;

  static const double _band = 70;

  /// Половину круга блик стоит за краем: непрерывный бег утомляет.
  static const _run = 0.55;

  @override
  void paint(Canvas canvas, Size size) {
    if (!move.isAnimating || move.value > _run) return;
    final t = OrdoMotion.curve.transform(move.value / _run);
    final x = -_band + (size.width + _band * 2) * t;
    final rect = Rect.fromLTWH(x - _band / 2, 0, _band, size.height);
    canvas
      ..save()
      ..clipRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      )
      ..skew(-0.36, 0)
      ..translate(size.height * 0.18, 0)
      ..drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              OrdoColors.surface.withValues(alpha: 0),
              OrdoColors.surface.withValues(alpha: 0.5),
              OrdoColors.surface.withValues(alpha: 0),
            ],
          ).createShader(rect),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ShinePainter old) => false;
}
