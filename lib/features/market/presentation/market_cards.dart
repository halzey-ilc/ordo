import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_product_screen.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/team/team.dart' show QrCodeView;
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Верх экранов маркета: «Market · Бишкек», крупный заголовок и выход в
/// свой магазин для продавца.
class MarketHeader extends StatelessWidget {
  const new({required this.title, this.onExit, super.key});

  final String title;
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.marketCity,
                style: OrdoTypography.footnote.copyWith(
                  color: OrdoColors.muted,
                  fontWeight: OrdoTypography.semibold,
                ),
              ),
            ),
            if (onExit case final exit?)
              TextButton(onPressed: exit, child: Text(l10n.marketMyShop)),
          ],
        ),
        Text(title, style: OrdoTypography.largeTitle),
      ],
    );
  }
}

/// Бирюзовая плита открытой брони: что, где и код для продавца.
class ActiveOrderCard extends StatelessWidget {
  const new({required this.order, super.key});

  final MarketOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final muted = OrdoTypography.footnote.copyWith(
      color: OrdoColors.onPrimaryMuted,
    );
    return Pressable(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => OrderScreen(order: order)),
      ),
      child: Container(
        padding: const EdgeInsets.all(OrdoSpacing.xlg),
        decoration: const BoxDecoration(
          color: OrdoColors.primary,
          borderRadius: OrdoRadii.heroAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      orderStatusText(l10n, order.status),
                      order.shopName,
                      ?order.locationAddress,
                    ].join(' · '),
                    style: muted,
                  ),
                  const SizedBox(height: OrdoSpacing.xs),
                  Text(
                    l10n.marketOrderLine(order.title, order.total.format()),
                    style: OrdoTypography.head.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: OrdoSpacing.md),
            Column(
              children: [
                Text(l10n.marketCode, style: muted),
                Text(
                  order.code,
                  style: OrdoTypography.title1.copyWith(
                    color: OrdoColors.accent,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Строка товара в белой группе: фото или значок, магазины, цена «от».
class MarketProductRow extends StatelessWidget {
  const new({required this.product, super.key});

  final MarketProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoRow(
      leading: switch (product.photoPath) {
        final path? => ProductPhoto(path: path),
        null => OrdoIconTile(
          product.best.isSerial ? Icons.smartphone : Icons.headphones_outlined,
          color: OrdoColors.primaryContainer,
          iconColor: OrdoColors.primary,
        ),
      },
      title: product.title,
      subtitle: l10n.marketShopsCount(product.shops),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (product.offers.length > 1)
            Text(
              l10n.marketFrom,
              style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
            ),
          Text(product.best.price.format(), style: OrdoTypography.head),
        ],
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MarketProductScreen(product: product),
        ),
      ),
    );
  }
}

/// Список строк товаров одной группой или «ничего не нашли».
class MarketProductList extends StatelessWidget {
  const new({required this.products, super.key});

  final List<MarketProduct> products;

  @override
  Widget build(BuildContext context) => products.isEmpty
      ? Padding(
          padding: const EdgeInsets.all(OrdoSpacing.xl),
          child: Text(
            AppLocalizations.of(context).marketNothing,
            textAlign: TextAlign.center,
            style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
          ),
        )
      : OrdoGroup(
          margin: EdgeInsets.zero,
          children: [
            for (final product in products) MarketProductRow(product: product),
          ],
        );
}

/// Код брони крупно и QR: продавец сверяет его при выдаче.
class OrderCode extends StatelessWidget {
  const new({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(OrdoSpacing.md),
        decoration: const BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.lgAll,
        ),
        child: QrCodeView(data: 'ordo:order:$code', size: 160),
      ),
      const SizedBox(height: OrdoSpacing.md),
      Text(code, style: OrdoTypography.largeTitle.copyWith(letterSpacing: 8)),
    ],
  );
}
