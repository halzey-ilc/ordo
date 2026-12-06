import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/catalog/presentation/category_dialog.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Список товаров организации: поиск, категории, добавление.
class CatalogScreen extends ConsumerWidget {
  const new({
    required this.onOpenProduct,
    required this.onAddProduct,
    this.onReceive,
    this.onScan,
    super.key,
  });

  final ValueChanged<String> onOpenProduct;
  final VoidCallback onAddProduct;

  /// Кнопка витрины компонентов; задаётся только в dev-сборке.
  /// Приход товара на склад.
  final VoidCallback? onReceive;

  /// Сканер: найти телефон по IMEI.
  final VoidCallback? onScan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(catalogProductsProvider);
    final canEdit = ref.watch(canEditCatalogProvider).value ?? false;
    final hasFilter = ref.watch(
      catalogFilterStateProvider.select(
        (f) => f.categoryId != null || f.query.trim().isNotEmpty,
      ),
    );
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.catalogTitle,
                          style: OrdoTypography.headline,
                        ),
                      ),
                      if (onScan case final scan?)
                        IconButton(
                          tooltip: l10n.cashierScan,
                          onPressed: scan,
                          icon: const Icon(Icons.qr_code_scanner),
                        ),
                    ],
                  ),
                  const SizedBox(height: OrdoSpacing.xs),
                  const SyncStatusBar(),
                  const SizedBox(height: OrdoSpacing.md),
                  OrdoTextField(
                    label: l10n.catalogSearch,
                    hint: l10n.catalogSearchHint,
                    textInputAction: TextInputAction.search,
                    onChanged: ref
                        .read(catalogFilterStateProvider.notifier)
                        .setQuery,
                  ),
                ],
              ),
            ),
            _CategoryBar(canEdit: canEdit),
            const SizedBox(height: OrdoSpacing.sm),
            Expanded(
              child: switch (products) {
                AsyncData(value: final items) when items.isEmpty => Center(
                  child: Text(
                    hasFilter ? l10n.catalogNothingFound : l10n.catalogEmpty,
                    style: OrdoTypography.body.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
                AsyncData(value: final items) => _ProductList(
                  items: items,
                  onOpen: onOpenProduct,
                ),
                // Локальная база отвечает за миллисекунды: индикатор загрузки
                // только мелькал бы, поэтому до первых данных экран пуст.
                _ => const SizedBox.shrink(),
              },
            ),
            Padding(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              child: Row(
                children: [
                  if (onReceive case final receive?)
                    Expanded(
                      child: OrdoButton(
                        label: l10n.homeReceipt,
                        icon: Icons.qr_code_scanner,
                        onPressed: receive,
                      ),
                    ),
                  if (onReceive != null && canEdit)
                    const SizedBox(width: OrdoSpacing.sm),
                  if (canEdit)
                    Expanded(
                      child: OrdoButton.secondary(
                        label: l10n.catalogAddProduct,
                        onPressed: onAddProduct,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends ConsumerWidget {
  const new({required this.canEdit});

  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(catalogCategoriesProvider).value ?? const [];
    final selected = ref.watch(
      catalogFilterStateProvider.select((f) => f.categoryId),
    );
    final filter = ref.read(catalogFilterStateProvider.notifier);
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
        children: [
          OrdoChip(
            label: l10n.catalogAllCategories,
            selected: selected == null,
            onSelected: (_) => filter.setCategory(null),
          ),
          for (final category in categories) ...[
            const SizedBox(width: OrdoSpacing.sm),
            OrdoChip(
              label: category.name,
              selected: selected == category.id,
              onSelected: (on) => filter.setCategory(on ? category.id : null),
            ),
          ],
          if (canEdit) ...[
            const SizedBox(width: OrdoSpacing.xs),
            IconButton(
              tooltip: l10n.catalogNewCategory,
              onPressed: () => showNewCategoryDialog(context, ref),
              icon: const Icon(Icons.add),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const new({required this.items, required this.onOpen});

  final List<CatalogProduct> items;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: OrdoSpacing.sm),
      itemBuilder: (context, index) => _ProductTile(
        product: items[index],
        onTap: () => onOpen(items[index].id),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const new({required this.product, required this.onTap});

  final CatalogProduct product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tracking = switch (product.tracking) {
      ProductTracking.serial => l10n.catalogTrackingSerial,
      ProductTracking.quantity => l10n.catalogTrackingQuantity,
    };
    return Pressable(
      onPressed: onTap,
      child: OrdoCard(
        child: Row(
          children: [
            ProductPhoto(path: product.photoPath),
            const SizedBox(width: OrdoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: OrdoTypography.subtitle),
                  const SizedBox(height: OrdoSpacing.xxs),
                  Text(
                    [
                      ?product.brand,
                      tracking,
                      l10n.catalogVariants(product.variantCount),
                    ].join(' · '),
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
      ),
    );
  }
}
