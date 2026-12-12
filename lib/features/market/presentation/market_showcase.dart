import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_product_screen.dart';
import 'package:ordo/features/market/presentation/market_shop_screen.dart';
import 'package:ordo/features/market/presentation/product_art.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void _open(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Магазины кружками в цветном кольце.
class MarketShopCircles extends StatelessWidget {
  const new({required this.shops, super.key});

  final List<({String orgId, String name})> shops;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 92,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: shops.length,
      separatorBuilder: (_, _) => const SizedBox(width: OrdoSpacing.md),
      itemBuilder: (context, i) {
        final shop = shops[i];
        return Pressable(
          onPressed: () => _open(
            context,
            MarketShopScreen(orgId: shop.orgId, name: shop.name),
          ),
          child: SizedBox(
            width: 68,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [OrdoColors.accentTop, OrdoColors.primaryLight],
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: OrdoColors.background,
                      shape: BoxShape.circle,
                    ),
                    child: OrdoAvatar(shop.name, size: 54, colorful: true),
                  ),
                ),
                const SizedBox(height: OrdoSpacing.xs),
                Text(
                  shop.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.caption,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

/// Большая плита: где упала цена, иначе популярный товар. Рядом две малые:
/// «Торг» и «Продать свой».
class MarketHero extends StatelessWidget {
  const new({
    required this.product,
    required this.onSell,
    this.oldPrice,
    this.onTorg,
    super.key,
  });

  final MarketProduct product;

  /// Цена до снижения. `null` — не снижалась.
  final Money? oldPrice;
  final VoidCallback? onTorg;
  final VoidCallback onSell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final best = product.best;
    return SizedBox(
      height: 264,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 5,
            child: Pressable(
              onPressed: () =>
                  _open(context, MarketProductScreen(product: product)),
              child: Container(
                padding: const EdgeInsets.all(OrdoSpacing.lg),
                decoration: const BoxDecoration(
                  gradient: OrdoGradients.primary,
                  borderRadius: OrdoRadii.lgAll,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Телефон наклонён и выходит за край плиты, как в витрине.
                    Positioned(
                      right: -OrdoSpacing.xl,
                      bottom: OrdoSpacing.xxl + OrdoSpacing.md,
                      child: Transform.rotate(
                        angle: -0.14,
                        child: ProductArt(
                          offer: product.best,
                          photoPath: product.photoPath,
                          height: 140,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Label(
                          oldPrice == null
                              ? l10n.marketBestPrice
                              : l10n.marketPriceDropped,
                          OrdoColors.primarySoft,
                        ),
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: OrdoTypography.title2.copyWith(
                            color: OrdoColors.onGraphite,
                          ),
                        ),
                        const Spacer(),
                        if (oldPrice case final old?)
                          Text(
                            old.format(),
                            style: OrdoTypography.footnote.copyWith(
                              color: OrdoColors.onPrimaryMuted,
                              decoration: TextDecoration.lineThrough,
                              decorationColor: OrdoColors.onPrimaryMuted,
                            ),
                          ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            best.price.format(),
                            style: OrdoTypography.title2.copyWith(
                              color: OrdoColors.onGraphite,
                            ),
                          ),
                        ),
                        Text(
                          l10n.marketHeroShops(product.shops),
                          style: OrdoTypography.footnote.copyWith(
                            color: OrdoColors.onPrimaryMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: OrdoSpacing.sm),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: _Tile(
                    label: l10n.marketTorgShort,
                    text: l10n.marketTorgTile,
                    labelColor: OrdoColors.torgSignal,
                    textColor: OrdoColors.torgText,
                    decoration: const BoxDecoration(
                      gradient: OrdoGradients.torg,
                      borderRadius: OrdoRadii.lgAll,
                    ),
                    onTap: onTorg,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.sm),
                Expanded(
                  flex: 5,
                  child: _Tile(
                    label: l10n.marketSellOwn,
                    text: l10n.marketSellTile,
                    labelColor: OrdoColors.graphite,
                    textColor: OrdoColors.graphite,
                    decoration: const BoxDecoration(
                      gradient: OrdoGradients.accentSoft,
                      borderRadius: OrdoRadii.lgAll,
                    ),
                    onTap: onSell,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const new(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: OrdoTypography.caption.copyWith(color: color),
  );
}

class _Tile extends StatelessWidget {
  const new({
    required this.label,
    required this.text,
    required this.labelColor,
    required this.textColor,
    required this.decoration,
    required this.onTap,
  });

  final String label;
  final String text;
  final Color labelColor;
  final Color textColor;
  final BoxDecoration decoration;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Container(
      padding: const EdgeInsets.all(OrdoSpacing.md),
      decoration: decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Label(label, labelColor),
          const SizedBox(height: OrdoSpacing.xs),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.fade,
              style: OrdoTypography.head.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    ),
  );
}

/// «Забрать сегодня»: карточки с фото, листаются вбок.
class MarketCarousel extends StatelessWidget {
  const new({required this.products, super.key});

  final List<MarketProduct> products;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 196,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: OrdoSpacing.sm),
        itemBuilder: (context, i) {
          final product = products[i];
          return Pressable(
            onPressed: () =>
                _open(context, MarketProductScreen(product: product)),
            child: Container(
              width: 156,
              padding: const EdgeInsets.all(OrdoSpacing.md),
              decoration: const BoxDecoration(
                color: OrdoColors.surface,
                borderRadius: OrdoRadii.lgAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Center(
                      child: ProductArt(
                        offer: product.best,
                        photoPath: product.photoPath,
                        height: 88,
                      ),
                    ),
                  ),
                  Text(
                    l10n.marketFromPrice(product.best.price.format()),
                    style: OrdoTypography.label,
                  ),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
