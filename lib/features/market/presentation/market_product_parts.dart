import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/mall.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/variant_parts.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Память кнопками справа от названия. Варианты без памяти в названии
/// (наушники, чехлы) показываем обычными чипами под ним.
class StoragePicker extends StatelessWidget {
  const new({
    required this.variants,
    required this.current,
    required this.onSelected,
    super.key,
  });

  final List<MarketProduct> variants;
  final MarketProduct current;
  final ValueChanged<MarketProduct> onSelected;

  static List<String> storages(List<MarketProduct> variants) =>
      {for (final v in variants) ?storageOf(v.best.variantName)}.toList();

  @override
  Widget build(BuildContext context) {
    final selected = storageOf(current.best.variantName);
    return Container(
      padding: const EdgeInsets.all(OrdoSpacing.xxs),
      decoration: const BoxDecoration(
        color: OrdoColors.surfaceSunken,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in storages(variants))
            Semantics(
              button: true,
              selected: s == selected,
              child: GestureDetector(
                onTap: () {
                  final next = withStorage(variants, current, s);
                  if (next != null) onSelected(next);
                },
                child: AnimatedContainer(
                  duration: OrdoMotion.of(context, OrdoMotion.fast),
                  constraints: const BoxConstraints(
                    minHeight: OrdoSizes.compactControl,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.md,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: s == selected
                        ? OrdoColors.surface
                        : OrdoColors.transparent,
                    boxShadow: s == selected ? OrdoShadows.thumb : null,
                    borderRadius: OrdoRadii.pillAll,
                  ),
                  child: Text(
                    // «ГБ» понятны и так, «ТБ» оставляем: «1» ни о чём.
                    s.replaceFirst(RegExp(r'\s*ГБ$'), ''),
                    semanticsLabel: s,
                    style: OrdoTypography.label,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Кружки цветов поверх фото: только те, что есть в наличии с этой памятью.
class FinishPicker extends StatelessWidget {
  const new({
    required this.variants,
    required this.current,
    required this.onSelected,
    super.key,
  });

  final List<MarketProduct> variants;
  final MarketProduct current;
  final ValueChanged<MarketProduct> onSelected;

  @override
  Widget build(BuildContext context) {
    final storage = storageOf(current.best.variantName);
    final finishes = <PhoneFinish, MarketProduct>{};
    for (final v in variants) {
      final finish = PhoneFinish.fromName(v.best.variantName);
      if (finish != null && storageOf(v.best.variantName) == storage) {
        finishes.putIfAbsent(finish, () => v);
      }
    }
    if (finishes.length < 2) return const SizedBox.shrink();
    return Column(
      children: [
        for (final MapEntry(:key, :value) in finishes.entries)
          Semantics(
            button: true,
            selected: value.best.groupKey == current.best.groupKey,
            label: value.best.variantName,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(value),
              child: SizedBox.square(
                dimension: OrdoSizes.controlSmall,
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 2,
                        color: value.best.groupKey == current.best.groupKey
                            ? OrdoColors.primary
                            : OrdoColors.transparent,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: key.colors[1],
                        shape: BoxShape.circle,
                        border: Border.all(color: OrdoColors.border),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// «Лучшая цена» и как она менялась. График появляется, когда цена хоть
/// раз изменилась: прямая линия ничего не говорит.
class BestPriceCard extends ConsumerWidget {
  const new({required this.product, super.key});

  final MarketProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final price = product.best.price;
    final ids = {for (final o in product.offers) o.variantId}.toList()..sort();
    final history = bestPriceHistory(
      ref.watch(priceHistoryProvider(ids.join(','))).value ?? const [],
      currency: price.currency,
    );
    final monthAgo = DateTime.now().subtract(const Duration(days: 30));
    final before =
        history.where((p) => p.at.isBefore(monthAgo)).lastOrNull ??
        history.firstOrNull;
    final drop = before == null ? null : before.price - price;
    final saving = product.maxPrice - price;
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.marketBestPrice.toUpperCase(),
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          Wrap(
            spacing: OrdoSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OrdoPrice(
                price,
                style: OrdoTypography.amountMedium,
                unitSize: 17,
              ),
              if (drop != null && drop.isPositive)
                OrdoBadge(
                  l10n.marketPriceDrop(drop.format()),
                  tone: OrdoBadgeTone.success,
                ),
            ],
          ),
          if (saving.isPositive)
            Text(
              l10n.marketCheaperThan(saving.format()),
              style: OrdoTypography.footnote.copyWith(
                color: OrdoColors.success,
              ),
            ),
          if (history.length > 1) ...[
            const SizedBox(height: OrdoSpacing.sm),
            SizedBox(
              height: 54,
              width: double.infinity,
              child: CustomPaint(
                painter: _PricePainter([
                  for (final p in history) (p.at, p.price),
                  (DateTime.now(), price),
                ]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PricePainter extends CustomPainter {
  const new(this.points);

  final List<(DateTime, Money)> points;

  @override
  void paint(Canvas canvas, Size size) {
    final from = points.first.$1.millisecondsSinceEpoch;
    final span = max(1, points.last.$1.millisecondsSinceEpoch - from);
    final values = [for (final (_, m) in points) m.amountMinor];
    final low = values.reduce(min);
    final range = max(1, values.reduce(max) - low);
    Offset at(int i) => Offset(
      (points[i].$1.millisecondsSinceEpoch - from) / span * (size.width - 8),
      6 + (1 - (values[i] - low) / range) * (size.height - 12),
    );
    // Линия монотонная: горбов, которых у цены не было, она не рисует.
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      final from = at(i - 1);
      final to = at(i);
      final middle = (from.dx + to.dx) / 2;
      line.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }
    final end = at(points.length - 1);
    final area = Path.from(line)
      ..lineTo(end.dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              OrdoColors.primary.withValues(alpha: 0.18),
              OrdoColors.primary.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round
          ..color = OrdoColors.primary,
      )
      ..drawCircle(end, 4, Paint()..color = OrdoColors.primary);
  }

  @override
  bool shouldRepaint(_PricePainter old) => old.points != points;
}

/// Схема «Где забрать»: места магазинов и цены над ними.
class MallPreview extends StatelessWidget {
  const new({
    required this.offers,
    required this.selected,
    required this.onOpen,
    super.key,
  });

  final List<MarketOffer> offers;
  final MarketOffer selected;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Здание выбранного магазина, его соседи по цене рядом.
    final mall = Mall.from([...offers]).firstWhere(
      (m) => m.shops.any((s) => s.locationId == selected.locationId),
      orElse: () => const Mall(name: '', shops: []),
    );
    if (mall.shops.isEmpty) return const SizedBox.shrink();
    final shops = mall.shops.take(6).toList();
    final total = {for (final o in offers) o.locationId}.length;
    return Semantics(
      button: true,
      label: l10n.mallOpen,
      child: Pressable(
        onPressed: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.marketWhere} · ${mall.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.head,
                  ),
                ),
                Text(
                  l10n.mallMap3d,
                  style: OrdoTypography.label.copyWith(
                    color: OrdoColors.primary,
                  ),
                ),
                const Icon(
                  OrdoIcons.chevronRight,
                  size: 18,
                  color: OrdoColors.primary,
                ),
                const SizedBox(width: OrdoSpacing.sm),
                // Сколько магазинов с этим товаром — в здании выбранного.
                Text(
                  l10n.mallShopsOf(mall.shops.length, total),
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Container(
              height: 124,
              padding: const EdgeInsets.all(OrdoSpacing.sm),
              decoration: const BoxDecoration(
                color: OrdoColors.background,
                borderRadius: OrdoRadii.mdAll,
              ),
              child: Column(
                children: [
                  for (var row = 0; row < 2; row++) ...[
                    // Проход между рядами.
                    if (row == 1)
                      Container(
                        height: 8,
                        margin: const EdgeInsets.symmetric(
                          vertical: OrdoSpacing.xs,
                        ),
                        decoration: const BoxDecoration(
                          color: OrdoColors.surface,
                          borderRadius: OrdoRadii.pillAll,
                        ),
                      ),
                    Expanded(
                      child: Row(
                        spacing: OrdoSpacing.sm,
                        children: [
                          for (var i = row * 3; i < row * 3 + 3; i++)
                            Expanded(
                              child: _Cell(
                                shop: i < shops.length ? shops[i] : null,
                                selected: selected,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const new({required this.shop, required this.selected});

  final MallShop? shop;
  final MarketOffer selected;

  @override
  Widget build(BuildContext context) {
    final shop = this.shop;
    final active = shop?.locationId == selected.locationId;
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: OrdoColors.surfaceSunken,
        borderRadius: OrdoRadii.smAll,
        border: Border.all(color: OrdoColors.border),
      ),
      child: shop == null
          ? null
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.sm,
                  vertical: OrdoSpacing.xxs,
                ),
                decoration: BoxDecoration(
                  color: active ? OrdoColors.primary : OrdoColors.surface,
                  borderRadius: OrdoRadii.pillAll,
                  boxShadow: OrdoShadows.thumb,
                ),
                child: OrdoPrice(
                  shop.offers.first.price,
                  showUnit: false,
                  style: OrdoTypography.caption.copyWith(
                    color: active ? OrdoColors.onGraphite : OrdoColors.graphite,
                  ),
                ),
              ),
            ),
    );
  }
}

/// Кто продаёт выбранное: скорость ответа и «Связаться» рядом со схемой.
class SellerRow extends ConsumerWidget {
  const new({required this.offer, required this.onContact, super.key});

  final MarketOffer offer;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contact = ref.watch(shopContactProvider(offer.orgId)).value;
    final reply = contact?.replyMinutes;
    final online = contact?.online ?? false;
    return Row(
      spacing: OrdoSpacing.md,
      children: [
        ShopAvatar(name: offer.shopName),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                offer.shopName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrdoTypography.head,
              ),
              Text(
                reply != null
                    ? l10n.marketReplies(reply)
                    : online
                    ? l10n.marketOnline
                    : offer.locationAddress ?? offer.locationName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OrdoTypography.footnote.copyWith(
                  color: reply == null && !online
                      ? OrdoColors.muted
                      : OrdoColors.success,
                ),
              ),
            ],
          ),
        ),
        OrdoButton.small(label: l10n.marketContact, onPressed: onContact),
      ],
    );
  }
}

/// Магазин в списке товара: отметка выбора, адрес, штуки, цена.
class OfferRow extends StatelessWidget {
  const new({
    required this.offer,
    required this.best,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final MarketOffer offer;
  final bool best;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoRow(
      leading: ShopAvatar(name: offer.shopName, highlight: selected),
      title: offer.shopName,
      subtitle: [
        offer.locationAddress ?? offer.locationName,
        stockTag(l10n, offer.qty),
      ].join(' · '),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(offer.price.format(), style: OrdoTypography.head),
          if (best) OrdoBadge(l10n.marketBest, tone: OrdoBadgeTone.accent),
        ],
      ),
      emphasized: selected,
      chevron: false,
      onTap: onTap,
    );
  }
}
