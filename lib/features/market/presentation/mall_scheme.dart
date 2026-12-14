import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/mall.dart';
import 'package:ordo/features/market/presentation/mall_camera.dart';
import 'package:ordo/features/market/presentation/mall_painter.dart';

/// Здание этажами в объёме. Это схема, а не план: места магазинов стоят
/// по порядку номеров, настоящей расстановки мы не знаем.
///
/// Палец крутит здание на все 360° с инерцией и наклоняет его, два пальца
/// приближают. Всё рисует один художник: кадр поворота не перестраивает
/// дерево виджетов.
class MallScheme extends StatefulWidget {
  const new({
    required this.mall,
    required this.floor,
    required this.selected,
    required this.onFloor,
    required this.onShop,
    required this.floorLabel,
    super.key,
  });

  final Mall mall;
  final int floor;
  final MallShop? selected;
  final ValueChanged<int> onFloor;
  final ValueChanged<MallShop> onShop;
  final String Function(int floor) floorLabel;

  @override
  State<MallScheme> createState() => _MallSchemeState();
}

class _MallSchemeState extends State<MallScheme> with TickerProviderStateMixin {
  static const double _restTurn = -36 * pi / 180;

  /// Между сложенными этажами и вокруг выбранного.
  static const double _step = 30;
  static const double _below = 44;
  static const double _above = 138;

  late final _turn = AnimationController.unbounded(
    vsync: this,
    value: _restTurn,
  );
  late final _floors = AnimationController(
    vsync: this,
    duration: OrdoMotion.slow,
    value: 1,
  );
  late final _route = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  final _tilt = ValueNotifier<double>(56 * pi / 180);
  final _zoom = ValueNotifier<double>(1);
  final _labels = MallLabels();

  late List<double> _from = _heights();
  late List<double> _to = _heights();
  double _zoomStart = 1;
  bool _shown = false;

  /// Выше выбранного этажи раздвинуты: он виден целиком.
  List<double> _heights() => [
    for (var f = 1; f <= widget.mall.floors; f++)
      (f - 1) * _step +
          (f >= widget.floor && f > 1 ? _below - _step : 0) +
          (f > widget.floor ? _above - _step : 0),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = OrdoMotion.isReduced(context);
    if (still) {
      _route.stop();
    } else if (!_route.isAnimating) {
      _route.repeat();
    }
    if (_shown) return;
    _shown = true;
    if (still) return;
    // Выход на сцену: этажи съезжаются, здание делает пол-оборота.
    _from = [for (final (i, h) in _to.indexed) h + (i + 1) * _step * 2.4];
    _floors
      ..duration = const Duration(milliseconds: 1100)
      ..forward(from: 0);
    _turn.value = _facing(_restTurn) + pi;
    _turnTo(_facing(_restTurn), const Duration(milliseconds: 1300));
  }

  @override
  void didUpdateWidget(MallScheme old) {
    super.didUpdateWidget(old);
    final mallChanged = old.mall.floors != widget.mall.floors;
    if (mallChanged || old.floor != widget.floor) {
      _from = mallChanged ? _heights() : _now();
      _to = _heights();
      _floors
        ..duration = OrdoMotion.of(context, OrdoMotion.slow)
        ..forward(from: 0);
    }
    if (old.selected?.locationId != widget.selected?.locationId) {
      _turnTo(
        _facing(_turn.value),
        OrdoMotion.of(context, const Duration(milliseconds: 700)),
      );
    }
  }

  List<double> _now() {
    final t = OrdoMotion.curve.transform(_floors.value);
    return [for (final (i, to) in _to.indexed) _from[i] + (to - _from[i]) * t];
  }

  /// Ближайший к [now] поворот, при котором выбранный магазин смотрит на
  /// зрителя, а не прячется за соседями.
  double _facing(double now) {
    final shops = widget.mall.onFloor(widget.floor);
    final at = shops.indexWhere(
      (s) => s.locationId == widget.selected?.locationId,
    );
    if (at < 0) return now;
    final back = MallPlan.cell(shops.length, at).center.dy < 0;
    final target = back ? _restTurn + pi : _restTurn;
    return target + ((now - target) / (2 * pi)).round() * 2 * pi;
  }

  void _turnTo(double turn, Duration duration) {
    if (duration == Duration.zero) {
      _turn.value = turn;
    } else {
      _turn.animateTo(turn, duration: duration, curve: OrdoMotion.curve);
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    _floors.dispose();
    _route.dispose();
    _tilt.dispose();
    _zoom.dispose();
    _labels.dispose();
    super.dispose();
  }

  MallCamera _camera(Size size) {
    final top = _to.last;
    // При любом повороте помещается диагональ этажа.
    final diagonal = sqrt(
      MallPlan.width * MallPlan.width + MallPlan.depth * MallPlan.depth,
    );
    final fit = min(
      (size.width - OrdoSpacing.xxxl * 2) / diagonal,
      (size.height - OrdoSpacing.xxxl) / (diagonal * 0.56 + top * 0.83),
    ).clamp(0.4, 1.3);
    return MallCamera(
      // Справа стоит выбор этажа: здание чуть левее середины.
      center: Offset(size.width / 2 - 14, size.height / 2),
      turn: _turn.value,
      tilt: _tilt.value,
      scale: fit * _zoom.value,
      lift: top / 2,
    );
  }

  void _onScale(ScaleUpdateDetails d) {
    _turn.value -= d.focalPointDelta.dx / 130;
    _tilt.value = (_tilt.value - d.focalPointDelta.dy / 260).clamp(0.45, 1.25);
    if (d.pointerCount > 1) {
      _zoom.value = (_zoomStart * d.scale).clamp(0.8, 2);
    }
  }

  void _onScaleEnd(ScaleEndDetails d) {
    final speed = -d.velocity.pixelsPerSecond.dx / 130;
    if (speed.abs() < 0.4 || OrdoMotion.isReduced(context)) return;
    _turn.animateWith(
      FrictionSimulation(0.12, _turn.value, speed.clamp(-14, 14)),
    );
  }

  void _onTap(Offset at, Size size) {
    final camera = _camera(size);
    final heights = _now();
    final active = widget.floor - 1;
    if (active >= heights.length) return;
    final shops = widget.mall.onFloor(widget.floor);
    final spot = camera.unproject(at, heights[active] + MallPainter.shopHeight);
    for (final (i, shop) in shops.indexed) {
      if (MallPlan.cell(shops.length, i).inflate(3).contains(spot)) {
        HapticFeedback.selectionClick().ignore();
        return widget.onShop(shop);
      }
    }
    for (var f = heights.length; f >= 1; f--) {
      if (f == widget.floor) continue;
      if (MallPlan.floor.contains(camera.unproject(at, heights[f - 1]))) {
        HapticFeedback.selectionClick().ignore();
        return widget.onFloor(f);
      }
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: (_) {
          _turn.stop();
          _zoomStart = _zoom.value;
        },
        onScaleUpdate: _onScale,
        onScaleEnd: _onScaleEnd,
        onTapUp: (d) => _onTap(d.localPosition, size),
        child: RepaintBoundary(
          child: CustomPaint(
            size: size,
            painter: MallPainter(
              repaint: Listenable.merge([_turn, _floors, _route, _tilt, _zoom]),
              camera: () => _camera(size),
              heights: _now,
              route: _route,
              mall: widget.mall,
              floor: widget.floor,
              selected: widget.selected,
              floorLabel: widget.floorLabel,
              labels: _labels,
              onShop: widget.onShop,
              direction: Directionality.of(context),
            ),
          ),
        ),
      );
    },
  );
}
