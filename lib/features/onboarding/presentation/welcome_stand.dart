import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/design_system.dart';

/// Где в сцене верх стенда: доля высоты. Туда же ставятся предметы.
const welcomeFloor = 0.8;

/// Стенд под лучом прожектора: три ступени с шафрановой кромкой.
class WelcomeStand extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(size: Size.infinite, painter: _StandPainter()),
  );
}

class _StandPainter extends CustomPainter {
  const new();

  /// Пылинки в луче: доля ширины, доля высоты, радиус.
  static const _dust = [
    (0.30, 0.22, 1.4), (0.67, 0.16, 1.1), (0.40, 0.41, 1.0), //
    (0.60, 0.34, 1.7), (0.35, 0.60, 1.2), (0.70, 0.53, 1.0),
    (0.26, 0.47, 0.9), (0.55, 0.10, 0.9), (0.74, 0.68, 1.3),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.width / 2;
    final floor = size.height * welcomeFloor;
    final unit = math.min(size.width, size.height * 0.95);

    final beam = Path()
      ..moveTo(centre - unit * 0.13, 0)
      ..lineTo(centre + unit * 0.13, 0)
      ..lineTo(centre + unit * 0.42, floor)
      ..lineTo(centre - unit * 0.42, floor)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = OrdoGradients.welcomeBeam.createShader(beam.getBounds())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    for (final (x, y, r) in _dust) {
      canvas.drawCircle(
        Offset(centre + (x - 0.5) * unit, y * size.height),
        r,
        Paint()..color = OrdoColors.onGraphite.withValues(alpha: 0.35),
      );
    }

    final height = unit * 0.05;
    // Снизу вверх: верхняя ступень перекрывает нижнюю.
    for (final (i, width) in const [0.98, 0.8, 0.62].indexed) {
      final rx = unit * width / 2;
      final ry = rx * 0.2;
      final y = floor + height * (2 - i) * 1.25;
      _step(canvas, Offset(centre, y), rx, ry, height, top: i == 2);
    }
  }

  void _step(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    double height, {
    required bool top,
  }) {
    final face = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
    final side = Path()
      ..addArc(face, 0, math.pi)
      ..lineTo(c.dx - rx, c.dy + height)
      ..arcTo(face.translate(0, height), math.pi, -math.pi, false)
      ..close();
    canvas
      ..drawPath(
        side,
        Paint()
          ..shader = OrdoGradients.welcomeStepSide.createShader(
            side.getBounds(),
          ),
      )
      ..drawOval(
        face,
        Paint()..shader = OrdoGradients.welcomeStep.createShader(face),
      )
      ..drawArc(
        face,
        math.pi * 0.06,
        math.pi * 0.88,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = top ? 2.4 : 1.2
          ..color = top
              ? OrdoColors.accent
              : OrdoColors.accent.withValues(alpha: 0.35),
      );
  }

  @override
  bool shouldRepaint(_StandPainter old) => false;
}

/// Объёмный знак Ordo: стоит на стенде и чуть покачивается.
class WelcomeMark extends StatefulWidget {
  const new({required this.size, super.key});

  final double size;

  @override
  State<WelcomeMark> createState() => _WelcomeMarkState();
}

class _WelcomeMarkState extends State<WelcomeMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (OrdoMotion.isReduced(context)) {
      _float.value = 0.5;
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _SolidMarkPainter(_float),
      ),
    ),
  );
}

class _SolidMarkPainter extends CustomPainter {
  new(this.float) : super(repaint: float);

  final Animation<double> float;

  /// Толщина знака в слоях поля 60 × 60.
  static const _layers = 9;

  @override
  void paint(Canvas canvas, Size size) {
    final lift = (Curves.easeInOut.transform(float.value) - 0.5) * 2;
    canvas
      ..save()
      ..scale(size.shortestSide / 60)
      // Тень на стенде: ближе к нему — темнее.
      ..drawOval(
        Rect.fromCenter(
          center: const Offset(30, 61),
          width: 34 - lift * 2,
          height: 5,
        ),
        Paint()
          ..color = OrdoColors.night.withValues(alpha: 0.42 + lift * 0.06)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
      )
      ..translate(0, -1.2 + lift * 0.9);
    for (final (path, light, dark) in [
      (OrdoMarkPainter.second, OrdoColors.onGraphite, OrdoColors.primarySoft),
      (OrdoMarkPainter.first, OrdoColors.accentTop, OrdoColors.accentPressed),
    ]) {
      _solid(canvas, path, light, dark);
    }
    canvas.restore();
  }

  void _solid(Canvas canvas, Path path, Color light, Color dark) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = OrdoMarkPainter.stroke;
    final edge = Color.lerp(dark, OrdoColors.night, 0.45)!;
    for (var i = _layers; i > 0; i--) {
      canvas.drawPath(
        path.shift(Offset(i * 0.22, i * 0.34)),
        line..color = Color.lerp(dark, edge, i / _layers)!,
      );
    }
    canvas
      ..drawPath(
        path,
        line
          ..shader = ui.Gradient.linear(
            const Offset(10, 4),
            const Offset(50, 56),
            [light, Color.lerp(light, dark, 0.65)!],
          ),
      )
      // Блик по верхней кромке: свет падает сверху слева.
      ..drawPath(
        path.shift(const Offset(-0.9, -1.3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.1
          ..color = OrdoColors.onGraphite.withValues(alpha: 0.55),
      );
  }

  @override
  bool shouldRepaint(_SolidMarkPainter old) => old.float != float;
}
