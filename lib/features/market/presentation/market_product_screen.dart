import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_shop_screen.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Товар и магазины (F-12): диапазон цен, магазины по порядку, бронь у
/// выбранного.
class MarketProductScreen extends ConsumerStatefulWidget {
  const new({required this.product, super.key});

  final MarketProduct product;

  @override
  ConsumerState<MarketProductScreen> createState() =>
      _MarketProductScreenState();
}

class _MarketProductScreenState extends ConsumerState<MarketProductScreen> {
  MarketSort _sort = MarketSort.cheaper;

  /// Выбранное предложение; по умолчанию самое дешёвое.
  late MarketOffer _selected = widget.product.best;
  var _busy = false;

  Future<void> _book() async {
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .placeOrder(_selected);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        ref.invalidate(myOrdersProvider);
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => OrderScreen(order: value)),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final product = widget.product;
    final best = product.best;
    final range = product.maxPrice == best.price
        ? best.price.format()
        : l10n.marketPriceRange(best.price.format(), product.maxPrice.format());
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.marketFind),
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Text(product.title, style: OrdoTypography.title1),
            const SizedBox(height: OrdoSpacing.xs),
            Text(range, style: OrdoTypography.largeTitle),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              [
                l10n.marketShopsCount(product.shops),
                if (product.warrantyMonths case final m? when m > 0)
                  l10n.marketWarranty(m),
              ].join(' · '),
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            if (product.offers.length > 1) ...[
              OrdoSegmentedControl<MarketSort>(
                segments: [
                  OrdoSegment(
                    value: MarketSort.cheaper,
                    label: l10n.marketSortCheaper,
                  ),
                  OrdoSegment(
                    value: MarketSort.inStock,
                    label: l10n.marketSortInStock,
                  ),
                ],
                selected: _sort,
                onChanged: (sort) => setState(() => _sort = sort),
              ),
              const SizedBox(height: OrdoSpacing.md),
            ],
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                for (final offer in product.sorted(_sort))
                  _OfferRow(
                    offer: offer,
                    best: identical(offer, best) && product.offers.length > 1,
                    selected: identical(offer, _selected),
                    onTap: () => setState(() => _selected = offer),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MarketShopScreen(
                      orgId: _selected.orgId,
                      name: _selected.shopName,
                    ),
                  ),
                ),
                child: Text(l10n.marketAboutShop(_selected.shopName)),
              ),
            ),
            Text(
              l10n.marketLiveHint,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.screen,
            OrdoSpacing.sm,
            OrdoSpacing.screen,
            OrdoSpacing.lg,
          ),
          child: OrdoButton(
            label: l10n.marketBookFor(_selected.price.format()),
            loading: _busy,
            onPressed: _book,
          ),
        ),
      ),
    );
  }
}

/// Магазин в списке товара: отметка выбора, адрес, штуки, цена.
class _OfferRow extends StatelessWidget {
  const new({
    required this.offer,
    required this.best,
    required this.selected,
    required this.onTap,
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
