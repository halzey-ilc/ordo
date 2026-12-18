part of 'market_product_parts.dart';

// Где забрать: схема этажа, продавец, строка магазина.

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
