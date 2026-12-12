import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';

/// Бегущий пунктир от входа по проходу к магазину. Показывает, куда
/// смотреть на схеме: точного плана здания у нас нет.
class MallRoute extends StatefulWidget {
  const new({required this.to, required this.aisle, super.key});

  final Offset to;

  /// Высота середины прохода.
  final double aisle;

  @override
  State<MallRoute> createState() => _MallRouteState();
}

class _MallRouteState extends State<MallRoute>
    with SingleTickerProviderStateMixin {
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OrdoMotion.isReduced(context)) {
      _run.stop();
    } else if (!_run.isAnimating) {
      _run.repeat();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: _RoutePainter(_run, widget.to, widget.aisle)),
  );
}

class _RoutePainter extends CustomPainter {
  new(this.run, this.to, this.aisle) : super(repaint: run);

  final Animation<double> run;
  final Offset to;
  final double aisle;

  static const double _step = 11;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width / 2, aisle)
      ..lineTo(to.dx, aisle)
      ..lineTo(to.dx, to.dy);
    final dots = <Offset>[];
    for (final metric in path.computeMetrics()) {
      for (var d = run.value * _step; d < metric.length; d += _step) {
        dots.add(metric.getTangentForOffset(d)!.position);
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      dots,
      Paint()
        ..color = OrdoColors.torgSignal
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.to != to || old.aisle != aisle;
}
