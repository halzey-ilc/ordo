import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/stock_pace.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Цвета точек на полосах остатков. Точек больше четырёх — цвета по кругу.
const List<Color> _placeColors = [
  OrdoColors.primary,
  OrdoColors.primarySoft,
  OrdoColors.accent,
  OrdoColors.chevron,
];

Color _placeColor(int index) => _placeColors[index % _placeColors.length];

/// «Товары · 4 800 000 сом» и легенда точек для полос в строках.
class StockListHeader extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pace = ref.watch(stockPaceProvider).value;
    final places = pace?.locations ?? const [];
    final value = pace?.value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.xlg,
        OrdoSpacing.sm,
        OrdoSpacing.xlg,
        OrdoSpacing.sm,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: OrdoSpacing.md,
        runSpacing: OrdoSpacing.xs,
        children: [
          Text(
            (value == null || value.isZero
                    ? l10n.goodsListTitle
                    : l10n.goodsListValue(value.format()))
                .toUpperCase(),
            style: OrdoTypography.footnote.copyWith(
              color: OrdoColors.muted,
              fontWeight: OrdoTypography.semibold,
            ),
          ),
          // Одна точка: сравнивать нечего.
          if (places.length > 1)
            Wrap(
              spacing: OrdoSpacing.md,
              children: [
                for (final (i, place) in places.indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _placeColor(i),
                          borderRadius: OrdoRadii.pillAll,
                        ),
                      ),
                      const SizedBox(width: OrdoSpacing.xs),
                      Text(
                        place.name,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Строка склада: фото, название, цена, остаток по точкам и крупное число.
class StockProductTile extends ConsumerWidget {
  const new({
    required this.product,
    required this.now,
    required this.onTap,
    super.key,
  });

  final CatalogProduct product;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pace = ref.watch(stockPaceProvider).value;
    final days = product.daysOnShelf(now);
    final urgent = product.isLow || product.isOut;
    final price = switch (product.minPrice) {
      final p? when product.variantCount > 1 => l10n.catalogPriceFrom(
        p.format(),
      ),
      final p? => p.format(),
      null => null,
    };
    final sold = pace?.sold[product.id] ?? 0;
    final perDay = pace?.perDay(product.id) ?? 0;
    final kinds = pace?.variants[product.id] ?? const <String>[];
    // Одна строка под названием: срочное важнее цены и цветов.
    final note = urgent
        ? [
            if (product.isOut) l10n.goodsOutOfStock else l10n.goodsBadgeLow,
            if (perDay > 0)
              l10n.goodsSoldPerDay(perDay)
            else if (sold > 0)
              l10n.goodsSoldMonth(sold),
          ].join(' · ')
        : [
            ?price,
            if (product.isStale(now) && days != null)
              l10n.goodsDaysOnShelf(days)
            else if (product.tradeInCount > 0)
              l10n.goodsFromTradeIn(product.tradeInCount)
            else if (kinds.isNotEmpty)
              kinds.join(', '),
          ].join(' · ');
    final muted = OrdoTypography.footnote.copyWith(color: OrdoColors.muted);
    final places = pace?.places[product.id] ?? const <PlaceStock>[];
    return Pressable(
      onPressed: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.lg,
          vertical: OrdoSpacing.md,
        ),
        child: Row(
          children: [
            ProductPhoto(
              path: product.photoPath,
              placeholder: product.tracking == ProductTracking.serial
                  ? const PhoneArt(height: 36)
                  : null,
            ),
            const SizedBox(width: OrdoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.callout.copyWith(
                      fontWeight: OrdoTypography.semibold,
                    ),
                  ),
                  if (note.isNotEmpty)
                    Text(
                      note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted.copyWith(
                        color: urgent ? OrdoColors.danger : null,
                      ),
                    ),
                  if (places.isNotEmpty && pace != null)
                    _PlaceBars(places: places, pace: pace),
                ],
              ),
            ),
            const SizedBox(width: OrdoSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${product.onHand}', style: OrdoTypography.title2),
                Text(l10n.goodsPieces, style: muted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Полоса из остатков по точкам. Длина — относительно [_full] штук: так
/// «34» и «3» отличаются на глаз.
class _PlaceBars extends StatelessWidget {
  const new({required this.places, required this.pace});

  final List<PlaceStock> places;
  final StockPace pace;

  static const _full = 40;

  @override
  Widget build(BuildContext context) {
    final order = [for (final l in pace.locations) l.id];
    final total = places.fold(0, (sum, p) => sum + p.qty);
    final sorted = [...places]
      ..sort(
        (a, b) => order.indexOf(a.locationId) - order.indexOf(b.locationId),
      );
    return Semantics(
      label: [for (final p in sorted) '${p.name}: ${p.qty}'].join(', '),
      child: Padding(
        padding: const EdgeInsets.only(top: OrdoSpacing.xs + 2),
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth * math.min(1, total / _full);
            return Row(
              spacing: 3,
              children: [
                for (final p in sorted)
                  Container(
                    width: math.max(5, width * p.qty / total - 3),
                    height: 5,
                    decoration: BoxDecoration(
                      color: _placeColor(order.indexOf(p.locationId)),
                      borderRadius: OrdoRadii.pillAll,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
