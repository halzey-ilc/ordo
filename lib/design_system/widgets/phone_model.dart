import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';
import 'package:ordo/design_system/tokens/colors.dart';
import 'package:ordo/design_system/tokens/motion.dart';
import 'package:ordo/design_system/widgets/phone_art.dart';

/// Рисованный телефон в объёме: палец крутит его вокруг оси на все 360°,
/// после отпускания он докручивается сам. При появлении делает оборот.
///
/// Это тот же [PhoneArt], только с толщиной: настоящих моделей у нас нет.
class PhoneModel extends StatefulWidget {
  const new({required this.height, this.finish = PhoneFinish.black, super.key});

  final double height;
  final PhoneFinish finish;

  @override
  State<PhoneModel> createState() => _PhoneModelState();
}

class _PhoneModelState extends State<PhoneModel>
    with SingleTickerProviderStateMixin {
  /// Лёгкий поворот: видно и заднюю стенку с камерой, и торец.
  static const _rest = -0.42;

  late final _turn = AnimationController.unbounded(vsync: this, value: _rest);
  bool _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shown) return;
    _shown = true;
    if (OrdoMotion.isReduced(context)) return;
    _turn
      ..value = _rest - 2 * pi
      ..animateTo(
        _rest,
        duration: const Duration(milliseconds: 1400),
        curve: OrdoMotion.curve,
      );
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  void _fling(DragEndDetails d) {
    final speed = (d.primaryVelocity ?? 0) / 90;
    if (speed.abs() < 0.5 || OrdoMotion.isReduced(context)) return;
    _turn.animateWith(
      FrictionSimulation(0.1, _turn.value, speed.clamp(-22, 22)),
    );
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onHorizontalDragStart: (_) => _turn.stop(),
    onHorizontalDragUpdate: (d) => _turn.value += d.delta.dx / 90,
    onHorizontalDragEnd: _fling,
    child: RepaintBoundary(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(widget.height * 0.8, widget.height * 1.06),
          painter: _ModelPainter(_turn, widget.finish),
        ),
      ),
    ),
  );
}

class _ModelPainter extends CustomPainter {
  new(this.turn, this.finish) : super(repaint: turn);

  final Animation<double> turn;
  final PhoneFinish finish;

  /// Толщина корпуса в единицах чертежа 140 × 285.
  static const double _depth = 15;
  static const _slices = 8;
  static const _body = Rect.fromLTWH(0, 0, 140, 285);
  static final _shape = RRect.fromRectAndRadius(
    _body,
    const Radius.circular(28),
  );

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.height / 1.06 / 285;
    final angle = turn.value;
    // Задней стенкой к зрителю, пока косинус положительный.
    final back = cos(angle) >= 0;
    _shadow(canvas, size, angle);

    Matrix4 at(double z) => Matrix4.identity()
      ..setEntry(3, 2, 0.0011)
      ..rotateX(-0.07)
      ..rotateY(angle)
      ..translateByDouble(-70, -142.5, z, 1);

    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2)
      ..scale(k);
    // Торец — стопка одинаковых пластин от дальней к ближней. Ось z
    // смотрит от зрителя, поэтому ближняя пластина — с меньшим z.
    final edge = Paint();
    for (var i = 0; i <= _slices; i++) {
      final part = i / _slices;
      final z = (0.5 - part) * _depth * (back ? 1 : -1);
      // Середина торца светлее краёв: металл скруглён.
      edge.color = Color.lerp(
        finish.colors.last,
        finish.colors.first,
        1 - (part - 0.5).abs() * 1.4,
      )!;
      canvas
        ..save()
        ..transform(at(z).storage)
        ..drawRRect(_shape, edge)
        ..restore();
    }
    canvas
      ..save()
      ..transform(at(_depth / 2 * (back ? -1 : 1)).storage);
    if (!back) {
      // С изнанки чертёж был бы зеркальным.
      canvas
        ..translate(_body.width, 0)
        ..scale(-1, 1);
    }
    paintPhoneFace(canvas, finish: finish, front: !back);
    _glare(canvas, angle);
    canvas
      ..restore()
      ..restore();
  }

  void _shadow(Canvas canvas, Size size, double angle) {
    final width = size.width * (0.34 + 0.34 * cos(angle).abs());
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.985),
      width: width,
      height: size.height * 0.05,
    );
    canvas.drawOval(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            OrdoColors.graphite.withValues(alpha: 0.26),
            OrdoColors.graphite.withValues(alpha: 0),
          ],
          transform: _Squash(rect),
        ).createShader(rect),
    );
  }

  /// Блик бежит по стеклу вслед за поворотом.
  void _glare(Canvas canvas, double angle) {
    final shift = sin(angle) * 1.6;
    canvas.drawRRect(
      _shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment(-1 + shift, -1),
          end: Alignment(1 + shift, 1),
          colors: [
            OrdoColors.surface.withValues(alpha: 0),
            OrdoColors.surface.withValues(alpha: 0.24),
            OrdoColors.surface.withValues(alpha: 0),
          ],
          stops: const [0.36, 0.5, 0.64],
        ).createShader(_body),
    );
  }

  @override
  bool shouldRepaint(_ModelPainter old) => old.finish != finish;
}

/// Круглый градиент, сплюснутый по форме тени.
class _Squash extends GradientTransform {
  const new(this.rect);

  final Rect rect;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final c = rect.center;
    final k = rect.width / rect.height;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(k, 1, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}
