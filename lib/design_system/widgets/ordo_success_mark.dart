import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';

/// Шафрановый круг, в котором рисуется галочка; от него расходятся кольца.
class OrdoSuccessMark extends StatefulWidget {
  const new({this.size = 96, super.key});

  final double size;

  @override
  State<OrdoSuccessMark> createState() => _OrdoSuccessMarkState();
}

class _OrdoSuccessMarkState extends State<OrdoSuccessMark>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: OrdoMotion.slow * 2,
  );
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (OrdoMotion.isReduced(context)) {
      _run.value = 1;
    } else {
      _run.forward();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _MarkPainter(_run),
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  new(this.run) : super(repaint: run);

  final Animation<double> run;

  @override
  void paint(Canvas canvas, Size size) {
    final t = run.value;
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final grow = const Interval(0, 0.45, curve: OrdoMotion.curve).transform(t);
    for (final delay in const [0.15, 0.35]) {
      final ring = Interval(delay, 1, curve: OrdoMotion.curve).transform(t);
      if (ring == 0 || ring == 1) continue;
      canvas.drawCircle(
        center,
        radius * (1 + ring * 0.9),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = OrdoColors.accent.withValues(alpha: 0.5 * (1 - ring)),
      );
    }
    canvas.drawCircle(
      center,
      radius * grow,
      Paint()..color = OrdoColors.accent,
    );
    final drawn = const Interval(
      0.3,
      0.75,
      curve: OrdoMotion.curve,
    ).transform(t);
    if (drawn == 0) return;
    final check = Path()
      ..moveTo(size.width * 0.29, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.72, size.height * 0.36);
    final metric = check.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * drawn),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.08
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = OrdoColors.graphite,
    );
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.run != run;
}
