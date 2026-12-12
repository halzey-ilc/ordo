import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/mall.dart';
import 'package:ordo/features/market/presentation/mall_route.dart';

/// Здание этажами в объёме. Это схема, а не план: места магазинов стоят
/// по порядку номеров, настоящей расстановки мы не знаем. Палец вбок
/// поворачивает здание.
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

class _MallSchemeState extends State<MallScheme> {
  static const _slab = Size(272, 176);
  static const double _tilt = 58 * pi / 180;

  double _turn = -38 * pi / 180;

  /// Высота этажа: выше выбранного раздвинуты, чтобы он был виден целиком.
  double _height(int floor) =>
      (floor - 1) * 52.0 + (floor > widget.floor ? 96 : 0);

  Matrix4 _matrix(double z) => Matrix4.identity()
    ..rotateX(_tilt)
    ..rotateZ(_turn)
    ..translateByDouble(0, 0, z, 1);

  @override
  Widget build(BuildContext context) {
    final floors = widget.mall.floors;
    final shops = widget.mall.onFloor(widget.floor);
    final at = shops.indexWhere(
      (s) => s.locationId == widget.selected?.locationId,
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (d) =>
          setState(() => _turn = (_turn + d.delta.dx / 200).clamp(-1.1, -0.2)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final total = _height(floors);
          // Центр здания по высоте: верхние этажи уходят вверх.
          final center = Offset(
            constraints.maxWidth / 2 - 16,
            constraints.maxHeight / 2 + total * sin(_tilt) / 2,
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (var f = 1; f <= floors; f++)
                Positioned(
                  left: center.dx - _slab.width / 2,
                  top: center.dy - _slab.height / 2,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _height(f)),
                    duration: OrdoMotion.of(context, OrdoMotion.slow),
                    curve: OrdoMotion.curve,
                    builder: (context, z, child) => Transform(
                      transform: _matrix(z),
                      alignment: Alignment.center,
                      child: child,
                    ),
                    child: AnimatedOpacity(
                      opacity: f == widget.floor ? 1 : 0.45,
                      duration: OrdoMotion.of(context, OrdoMotion.base),
                      child: _Floor(
                        size: _slab,
                        label: widget.floorLabel(f),
                        shops: widget.mall.onFloor(f),
                        selected: widget.selected,
                        active: f == widget.floor,
                        onFloor: () => widget.onFloor(f),
                        onShop: widget.onShop,
                      ),
                    ),
                  ),
                ),
              if (at >= 0) _pin(center, constraints.maxWidth, shops.length, at),
            ],
          );
        },
      ),
    );
  }

  /// Подпись магазина стоит ровно, хотя этаж наклонён: считаем, куда
  /// попала середина его места.
  Widget _pin(Offset center, double width, int count, int index) {
    final cell = _Floor.cell(_slab, count, index).center;
    final point = MatrixUtils.transformPoint(
      _matrix(_height(widget.floor)),
      cell - _slab.center(Offset.zero),
    );
    final x = center.dx + point.dx;
    // У края экрана подпись сдвигается внутрь, точка остаётся на месте.
    final shift = (x / width).clamp(0.1, 0.9);
    return Positioned(
      left: x,
      top: center.dy + point.dy,
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const FractionalTranslation(
              translation: Offset(-0.5, -1),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 2,
                    height: 12,
                    child: ColoredBox(color: OrdoColors.torgBackground),
                  ),
                  CircleAvatar(
                    radius: 5,
                    backgroundColor: OrdoColors.torgSignal,
                  ),
                ],
              ),
            ),
            FractionalTranslation(
              translation: Offset(-shift, -1),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 170),
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.md,
                    vertical: OrdoSpacing.xs,
                  ),
                  decoration: const BoxDecoration(
                    color: OrdoColors.torgBackground,
                    borderRadius: OrdoRadii.pillAll,
                    boxShadow: OrdoShadows.raised,
                  ),
                  child: Text(
                    widget.selected!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.torgSignal,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Плита этажа: два ряда мест и проход между ними.
class _Floor extends StatelessWidget {
  const new({
    required this.size,
    required this.label,
    required this.shops,
    required this.selected,
    required this.active,
    required this.onFloor,
    required this.onShop,
  });

  final Size size;
  final String label;
  final List<MallShop> shops;
  final MallShop? selected;
  final bool active;
  final VoidCallback onFloor;
  final ValueChanged<MallShop> onShop;

  static const double _gap = 6;
  static const double _aisle = 30;

  /// Мест в ряду: не меньше четырёх, чтобы пустой этаж был похож на этаж.
  static int _columns(int count) => max(4, (count / 2).ceil());

  static Rect cell(Size size, int count, int index) {
    final columns = _columns(count);
    final width = (size.width - _gap * (columns + 1)) / columns;
    final height = (size.height - _aisle - _gap * 2) / 2;
    final row = index ~/ columns;
    return Rect.fromLTWH(
      _gap + (index % columns) * (width + _gap),
      row == 0 ? _gap : _gap + height + _aisle,
      width,
      height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final at = shops.indexWhere((s) => s.locationId == selected?.locationId);
    return Semantics(
      button: !active,
      label: label,
      child: GestureDetector(
        onTap: active ? null : onFloor,
        child: Container(
          width: size.width,
          height: size.height,
          decoration: BoxDecoration(
            color: OrdoColors.background,
            borderRadius: OrdoRadii.mdAll,
            border: Border.all(color: OrdoColors.border, width: 1.5),
            boxShadow: OrdoShadows.raised,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Вход: от него идёт пунктир к магазину.
              Positioned(
                left: size.width / 2 - 13,
                bottom: -14,
                child: const SizedBox(
                  width: 26,
                  height: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: OrdoColors.primary,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(6),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: -OrdoSpacing.xl,
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: OrdoTypography.caption.copyWith(
                      fontWeight: OrdoTypography.bold,
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: (size.height - _aisle) / 2,
                height: _aisle,
                child: const ColoredBox(color: OrdoColors.surfaceSunken),
              ),
              for (var i = 0; i < _columns(shops.length) * 2; i++)
                Positioned.fromRect(
                  rect: cell(size, shops.length, i),
                  child: i < shops.length
                      ? _Place(
                          shop: shops[i],
                          selected: shops[i].locationId == selected?.locationId,
                          onTap: active ? () => onShop(shops[i]) : null,
                        )
                      : DecoratedBox(
                          decoration: BoxDecoration(
                            color: OrdoColors.surface.withValues(alpha: 0.6),
                            borderRadius: OrdoRadii.smAll,
                          ),
                        ),
                ),
              if (active && at >= 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: MallRoute(
                      to: cell(size, shops.length, at).center,
                      aisle: size.height / 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Place extends StatelessWidget {
  const new({required this.shop, required this.selected, required this.onTap});

  final MallShop shop;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: shop.name,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? OrdoColors.primary : OrdoColors.surface,
          borderRadius: OrdoRadii.smAll,
          // Жёсткая тень снизу: место выглядит кубиком, а не клеткой.
          boxShadow: [
            BoxShadow(
              color: selected ? OrdoColors.primaryLight : OrdoColors.border,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ExcludeSemantics(
          child: Text(
            '${shop.address.unit ?? OrdoAvatar.initials(shop.name)}',
            style: OrdoTypography.caption.copyWith(
              fontWeight: OrdoTypography.bold,
              color: selected ? OrdoColors.onGraphite : OrdoColors.muted,
            ),
          ),
        ),
      ),
    ),
  );
}
