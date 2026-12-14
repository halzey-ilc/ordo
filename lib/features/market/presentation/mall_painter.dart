import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/mall.dart';
import 'package:ordo/features/market/presentation/mall_camera.dart';

/// Готовые надписи: раскладывать текст в каждом кадре поворота дорого.
class MallLabels {
  final _ready = <(String, Color), TextPainter>{};

  TextPainter get(String text, Color color) =>
      _ready[(text, color)] ??= TextPainter(
        text: TextSpan(
          text: text,
          style: OrdoTypography.caption.copyWith(
            fontWeight: OrdoTypography.bold,
            color: color,
          ),
        ),
        maxLines: 1,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 170);

  void dispose() {
    for (final label in _ready.values) {
      label.dispose();
    }
    _ready.clear();
  }
}

/// Рисует здание: этажи снизу вверх, на этаже места от дальних к ближним.
/// Свет стоит на месте, поэтому при повороте грани светлеют и темнеют.
class MallPainter extends CustomPainter {
  new({
    required super.repaint,
    required this.camera,
    required this.heights,
    required this.route,
    required this.mall,
    required this.floor,
    required this.selected,
    required this.floorLabel,
    required this.labels,
    required this.onShop,
    required this.direction,
  });

  static const double shopHeight = 22;
  static const double _emptyHeight = 6;
  static const double _selectedHeight = 34;

  /// Шаг точек пути.
  static const double _dot = 11;

  final MallCamera Function() camera;
  final List<double> Function() heights;
  final Animation<double> route;
  final Mall mall;
  final int floor;
  final MallShop? selected;
  final String Function(int floor) floorLabel;
  final MallLabels labels;
  final ValueChanged<MallShop> onShop;
  final TextDirection direction;

  final _fill = Paint();

  /// Обводка того же цвета скругляет углы граней.
  final _soft = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 5;

  @override
  void paint(Canvas canvas, Size size) {
    final cam = camera();
    final levels = heights();
    _ground(canvas, cam);
    for (var f = 1; f <= levels.length; f++) {
      _floor(canvas, cam, f, levels[f - 1]);
    }
    // Надписи последними: этажи сверху их не перечёркивают.
    for (var f = 1; f <= levels.length; f++) {
      _floorTag(canvas, cam, f, levels[f - 1], active: f == floor);
    }
    if (floor <= levels.length) _pin(canvas, size, cam, levels[floor - 1]);
  }

  void _ground(Canvas canvas, MallCamera cam) {
    final at = cam.project((x: 0, y: 0, z: -14));
    final radius = MallPlan.width * 0.72 * cam.scale;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(1, cos(cam.tilt))
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(Offset.zero, radius, [
            OrdoColors.graphite.withValues(alpha: 0.16),
            OrdoColors.graphite.withValues(alpha: 0),
          ]),
      )
      ..restore();
  }

  void _floor(Canvas canvas, MallCamera cam, int f, double z) {
    final active = f == floor;
    final shops = mall.onFloor(f);
    if (!active) return _glass(canvas, cam, f, shops, z);
    _box(
      canvas,
      cam,
      MallPlan.floor,
      from: z - MallPlan.slab,
      to: z,
      color: OrdoColors.surface,
    );
    _plane(
      canvas,
      cam,
      const Rect.fromLTWH(
        -MallPlan.width / 2 + 4,
        -MallPlan.aisle / 2 + 4,
        MallPlan.width - 8,
        MallPlan.aisle - 8,
      ),
      z,
      OrdoColors.surfaceSunken,
    );
    _plane(
      canvas,
      cam,
      Rect.fromLTWH(-15, MallPlan.floor.bottom - 5, 30, 9),
      z,
      OrdoColors.accent,
    );

    final at = shops.indexWhere((s) => s.locationId == selected?.locationId);
    if (at >= 0) _path(canvas, cam, MallPlan.cell(shops.length, at), z);

    final order =
        [
          for (var i = 0; i < MallPlan.columns(shops.length) * 2; i++)
            (i, MallPlan.cell(shops.length, i)),
        ]..sort(
          (a, b) => cam
              .nearness(a.$2.center.dx, a.$2.center.dy)
              .compareTo(cam.nearness(b.$2.center.dx, b.$2.center.dy)),
        );
    for (final (i, cell) in order) {
      final shop = i < shops.length ? shops[i] : null;
      final chosen = i == at;
      final height = chosen
          ? _selectedHeight
          : shop == null
          ? _emptyHeight
          : shopHeight;
      _box(
        canvas,
        cam,
        cell.deflate(2),
        from: z,
        to: z + height,
        color: chosen
            ? OrdoColors.primary
            : shop == null
            ? OrdoColors.surfaceSunken
            : OrdoColors.primaryContainer,
      );
      if (shop == null) continue;
      _text(
        canvas,
        labels.get(
          '${shop.address.unit ?? OrdoAvatar.initials(shop.name)}',
          chosen ? OrdoColors.onGraphite : OrdoColors.primary,
        ),
        cam.project((x: cell.center.dx, y: cell.center.dy, z: z + height)),
      );
    }
  }

  /// Остальные этажи — стеклянные листы: видно, сколько их и где заняты
  /// места, но выбранный этаж они не забивают.
  void _glass(
    Canvas canvas,
    MallCamera cam,
    int f,
    List<MallShop> shops,
    double z,
  ) {
    Path outline(Rect r) => Path()
      ..addPolygon([
        for (final c in _corners(r)) cam.project((x: c.dx, y: c.dy, z: z)),
      ], true);
    final sheet = outline(MallPlan.floor);
    canvas
      ..drawPath(
        sheet,
        _fill..color = OrdoColors.surface.withValues(alpha: 0.42),
      )
      ..drawPath(
        sheet,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 1.5
          ..color = OrdoColors.primary.withValues(alpha: 0.22),
      );
    for (var i = 0; i < shops.length; i++) {
      canvas.drawPath(
        outline(MallPlan.cell(shops.length, i).deflate(3)),
        _fill..color = OrdoColors.primary.withValues(alpha: 0.14),
      );
    }
  }

  /// Номер этажа стоит у самого левого угла, где бы он сейчас ни был.
  void _floorTag(
    Canvas canvas,
    MallCamera cam,
    int f,
    double z, {
    required bool active,
  }) {
    if (mall.floors < 2) return;
    var left = cam.project((
      x: MallPlan.floor.left,
      y: MallPlan.floor.top,
      z: z,
    ));
    for (final c in _corners(MallPlan.floor).skip(1)) {
      final p = cam.project((x: c.dx, y: c.dy, z: z));
      if (p.dx < left.dx) left = p;
    }
    final label = labels.get(
      floorLabel(f),
      active ? OrdoColors.primary : OrdoColors.muted,
    );
    label.paint(
      canvas,
      Offset(max(6, left.dx - 6), left.dy - label.height - 10),
    );
  }

  static List<Offset> _corners(Rect r) => [
    r.topLeft,
    r.topRight,
    r.bottomRight,
    r.bottomLeft,
  ];

  /// Коробка: видимые боковые грани, затем крыша.
  void _box(
    Canvas canvas,
    MallCamera cam,
    Rect base, {
    required double from,
    required double to,
    required Color color,
  }) {
    final corners = _corners(base);
    const normals = [Offset(0, -1), Offset(1, 0), Offset(0, 1), Offset(-1, 0)];
    for (final (i, n) in normals.indexed) {
      // Грань смотрит от зрителя — её не видно.
      final facing = cam.nearness(n.dx, n.dy);
      if (facing <= 0) continue;
      final a = corners[i];
      final b = corners[(i + 1) % 4];
      final across = n.dx * cos(cam.turn) - n.dy * sin(cam.turn);
      // Свет слева: правые грани темнее.
      final shade = 0.10 + 0.13 * (1 + across) / 2 + 0.05 * (1 - facing);
      _quad(
        canvas,
        [
          cam.project((x: a.dx, y: a.dy, z: from)),
          cam.project((x: b.dx, y: b.dy, z: from)),
          cam.project((x: b.dx, y: b.dy, z: to)),
          cam.project((x: a.dx, y: a.dy, z: to)),
        ],
        Color.lerp(color, OrdoColors.graphite, shade)!,
        soft: false,
      );
    }
    _plane(canvas, cam, base, to, color);
  }

  void _plane(Canvas canvas, MallCamera cam, Rect r, double z, Color color) =>
      _quad(
        canvas,
        [for (final c in _corners(r)) cam.project((x: c.dx, y: c.dy, z: z))],
        color,
        soft: true,
      );

  void _quad(
    Canvas canvas,
    List<Offset> points,
    Color color, {
    required bool soft,
  }) {
    final path = Path()..addPolygon(points, true);
    canvas.drawPath(path, _fill..color = color);
    if (soft) canvas.drawPath(path, _soft..color = color);
  }

  /// Бегущие точки от входа к магазину.
  void _path(Canvas canvas, MallCamera cam, Rect cell, double z) {
    final points = MallPlan.route(cell);
    final dots = <Offset>[];
    var left = route.value * _dot;
    for (var i = 1; i < points.length; i++) {
      final a = points[i - 1];
      final step = points[i] - a;
      final length = step.distance;
      while (left < length) {
        final p = a + step * (left / length);
        dots.add(cam.project((x: p.dx, y: p.dy, z: z + 1)));
        left += _dot;
      }
      left -= length;
    }
    canvas.drawPoints(
      ui.PointMode.points,
      dots,
      Paint()
        ..color = OrdoColors.accentBottom
        ..strokeWidth = 5.5 * cam.scale
        ..strokeCap = StrokeCap.round,
    );
  }

  void _text(Canvas canvas, TextPainter label, Offset center) =>
      label.paint(canvas, center - Offset(label.width / 2, label.height / 2));

  /// Выбор этажа вместе с отступом от края.
  static const double _pickerWidth = 72;

  /// Имя выбранного магазина над его местом.
  void _pin(Canvas canvas, Size size, MallCamera cam, double z) {
    final shops = mall.onFloor(floor);
    final at = shops.indexWhere((s) => s.locationId == selected?.locationId);
    if (at < 0) return;
    final cell = MallPlan.cell(shops.length, at).center;
    final top = cam.project((x: cell.dx, y: cell.dy, z: z + _selectedHeight));
    final label = labels.get(shops[at].name, OrdoColors.torgSignal);
    final width = label.width + OrdoSpacing.md * 2;
    final height = label.height + OrdoSpacing.sm;
    // У края экрана подпись сдвигается внутрь, ножка остаётся на месте.
    // Справа стоит выбор этажа: под него подпись не заходит.
    final x = max(
      OrdoSpacing.sm,
      min(top.dx - width / 2, size.width - width - _pickerWidth),
    );
    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, top.dy - 30 - height, width, height),
      Radius.circular(height / 2),
    );
    final ink = Paint()..color = OrdoColors.torgBackground;
    canvas
      ..drawLine(
        top.translate(0, -30),
        top.translate(0, -11),
        Paint()
          ..color = OrdoColors.torgBackground
          ..strokeWidth = 2,
      )
      ..drawRRect(box, ink);
    label.paint(canvas, Offset(x + OrdoSpacing.md, box.top + OrdoSpacing.xs));
  }

  /// Для экранного диктора: магазины выбранного этажа — кнопки.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (size) {
    final cam = camera();
    final levels = heights();
    if (floor > levels.length) return const [];
    final shops = mall.onFloor(floor);
    return [
      for (final (i, shop) in shops.indexed)
        CustomPainterSemantics(
          rect: Rect.fromCircle(
            center: cam.project((
              x: MallPlan.cell(shops.length, i).center.dx,
              y: MallPlan.cell(shops.length, i).center.dy,
              z: levels[floor - 1] + shopHeight,
            )),
            radius: OrdoSizes.minTouchTarget / 2,
          ),
          properties: SemanticsProperties(
            button: true,
            selected: shop.locationId == selected?.locationId,
            label: shop.name,
            textDirection: direction,
            onTap: () => onShop(shop),
          ),
        ),
    ];
  };

  @override
  bool shouldRepaint(MallPainter old) =>
      old.mall != mall ||
      old.floor != floor ||
      old.selected?.locationId != selected?.locationId;

  // Поворот двигает места в каждом кадре; диктору хватает обновления при
  // смене этажа и магазина.
  @override
  bool shouldRebuildSemantics(MallPainter oldDelegate) =>
      shouldRepaint(oldDelegate);
}
