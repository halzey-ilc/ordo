import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/add_product_sheet.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Список товаров организации и добавление нового.
class CatalogScreen extends ConsumerWidget {
  const new({this.onOpenShowcase, this.onOpenTeam, super.key});

  /// Кнопка витрины компонентов; задаётся только в dev-сборке.
  final VoidCallback? onOpenShowcase;

  /// Экран команды. Кнопка видна только владельцу и администратору.
  final VoidCallback? onOpenTeam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(catalogProductsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.screen,
                OrdoSpacing.lg,
                OrdoSpacing.screen,
                OrdoSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.catalogTitle,
                          style: OrdoTypography.headline,
                        ),
                      ),
                      if (onOpenShowcase case final open?)
                        IconButton(
                          tooltip: l10n.catalogOpenShowcase,
                          onPressed: open,
                          icon: const Icon(Icons.widgets_outlined),
                        ),
                      if (onOpenTeam case final openTeam?)
                        TeamButton(onPressed: openTeam),
                      const SignOutButton(),
                    ],
                  ),
                  const SizedBox(height: OrdoSpacing.xs),
                  const SyncStatusBar(),
                ],
              ),
            ),
            Expanded(
              child: switch (products) {
                AsyncData(value: final items) when items.isEmpty => Center(
                  child: Text(
                    l10n.catalogEmpty,
                    style: OrdoTypography.body.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
                AsyncData(value: final items) => _ProductList(items: items),
                // Локальная база отвечает за миллисекунды: индикатор загрузки
                // только мелькал бы, поэтому до первых данных экран пуст.
                _ => const SizedBox.shrink(),
              },
            ),
            Padding(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              child: OrdoButton(
                label: l10n.catalogAddProduct,
                onPressed: () => showAddProductSheet(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const new({required this.items});

  final List<CatalogProduct> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: OrdoSpacing.sm),
      itemBuilder: (context, index) => _ProductTile(product: items[index]),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const new({required this.product});

  final CatalogProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tracking = switch (product.tracking) {
      ProductTracking.serial => l10n.catalogTrackingSerial,
      ProductTracking.quantity => l10n.catalogTrackingQuantity,
    };
    return OrdoCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: OrdoTypography.subtitle),
                const SizedBox(height: OrdoSpacing.xxs),
                Text(
                  '$tracking · ${l10n.catalogVariants(product.variantCount)}',
                  style: OrdoTypography.caption.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (product.minPrice case final price?)
            Text(
              product.variantCount > 1
                  ? l10n.catalogPriceFrom(price.format())
                  : price.format(),
              style: OrdoTypography.amountSmall,
            ),
        ],
      ),
    );
  }
}
