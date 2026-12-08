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
    final filter = ref.watch(catalogFilterStateProvider);
    final hasFilter =
        filter.categoryId != null ||
        filter.query.trim().isNotEmpty ||
        filter.stock != StockFilter.all;
    final total = switch (products) {
      AsyncData(value: final items) => items.fold(0, (n, p) => n + p.onHand),
      _ => null,
    };
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.xlg,
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.goodsTitle,
                            style: OrdoTypography.largeTitle,
                          ),
                        ),
                        if (total != null && !hasFilter)
                          Text(
                            l10n.goodsCount(total),
                            style: OrdoTypography.subhead.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (onScan case final scan?)
                    OrdoCircleButton(
                      icon: Icons.qr_code_scanner,
                      semanticLabel: l10n.cashierScan,
                      onPressed: scan,
                    ),
                  if (canEdit)
                    OrdoCircleButton(
                      icon: Icons.add,
                      semanticLabel: l10n.catalogAddProduct,
                      onPressed: onAddProduct,
                    ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
              child: SyncStatusBar(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.lg,
                OrdoSpacing.xs,
              ),
              child: _SearchField(
                hint: l10n.catalogSearchHint,
                onChanged: ref
                    .read(catalogFilterStateProvider.notifier)
                    .setQuery,
              ),
            ),
            _StockFilterBar(selected: filter.stock),
            _CategoryBar(canEdit: canEdit),
            const SizedBox(height: OrdoSpacing.sm),
            Expanded(
              child: switch (products) {
                AsyncData(value: final items) when items.isEmpty =>
                  hasFilter
                      ? Center(
                          child: Text(
                            l10n.catalogNothingFound,
                            style: OrdoTypography.body.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          child: OrdoEmptyState(
                            icon: Icons.inventory_2_outlined,
                            title: l10n.goodsEmptyTitle,
                            message: l10n.goodsEmptyText,
                            actions: [
                              if (onReceive case final receive?)
                                OrdoButton(
                                  label: l10n.homeReceipt,
                                  onPressed: receive,
                                ),
                              if (canEdit)
                                OrdoButton.secondary(
                                  label: l10n.catalogAddProduct,
                                  onPressed: onAddProduct,
                                ),
                            ],
                          ),
                        ),
                AsyncData(value: final items) => _ProductList(
                  items: items,
                  onOpen: onOpenProduct,
                  footer: onReceive == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.all(OrdoSpacing.lg),
                          child: OrdoButton.secondary(
                            label: l10n.homeReceipt,
                            icon: Icons.qr_code_scanner,
                            onPressed: onReceive,
                          ),
                        ),
                ),
                // Локальная база отвечает за миллисекунды: индикатор загрузки
                // только мелькал бы, поэтому до первых данных экран пуст.
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Поиск по названию, артикулу и штрихкоду.
class _SearchField extends StatelessWidget {
  const new({required this.hint, required this.onChanged});

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    style: OrdoTypography.body,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.search, color: OrdoColors.muted),
      enabledBorder: const OutlineInputBorder(
        borderRadius: OrdoRadii.pillAll,
        borderSide: BorderSide.none,
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: OrdoRadii.pillAll,
        borderSide: BorderSide(
          color: OrdoColors.primary,
          width: OrdoSizes.focusBorderWidth,
        ),
      ),
    ),
  );
}

/// Все · В наличии · Мало · Залежался · Trade-in.
class _StockFilterBar extends ConsumerWidget {
  const new({required this.selected});

  final StockFilter selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.read(catalogFilterStateProvider.notifier);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        children: [
          for (final (value, label) in [
            (StockFilter.all, l10n.goodsFilterAll),
            (StockFilter.inStock, l10n.goodsFilterInStock),
            (StockFilter.low, l10n.goodsFilterLow),
            (StockFilter.stale, l10n.goodsFilterStale),
            (StockFilter.tradeIn, l10n.goodsFilterTradeIn),
          ])
            Padding(
              padding: const EdgeInsets.only(right: OrdoSpacing.sm),
              child: OrdoChip(
                label: label,
                selected: selected == value,
                onSelected: (_) => filter.setStock(value),
              ),
            ),
        ],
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
    // Без категорий строка «Все» дублировала бы фильтр по остатку.
    if (categories.isEmpty) {
      if (!canEdit) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => showNewCategoryDialog(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l10n.catalogNewCategory),
        ),
      );
    }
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
  const new({required this.items, required this.onOpen, this.footer});

  final List<CatalogProduct> items;
  final ValueChanged<String> onOpen;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.tabBarClearance),
      children: [
        OrdoGroup(
          children: [
            for (final product in items)
              _ProductTile(
                product: product,
                now: now,
                onTap: () => onOpen(product.id),
              ),
          ],
        ),
        ?footer,
      ],
    );
  }
}

/// Строка товара: фото, название, подсказка о запасе, цена и значок остатка.
class _ProductTile extends StatelessWidget {
  const new({required this.product, required this.now, required this.onTap});

  final CatalogProduct product;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = product.daysOnShelf(now);
    final subtitle = [
      if (product.isOut)
        l10n.goodsOutOfStock
      else if (product.isStale(now) && days != null)
        l10n.goodsDaysOnShelf(days)
      else
        ?product.brand,
      if (product.tradeInCount > 0) l10n.goodsFromTradeIn(product.tradeInCount),
      if (product.variantCount > 1) l10n.catalogVariants(product.variantCount),
    ].join(' · ');
    final badge = product.isOut
        ? OrdoBadge(l10n.goodsBadgeOut, tone: OrdoBadgeTone.danger)
        : product.isStale(now)
        ? OrdoBadge(l10n.goodsBadgeStale, tone: OrdoBadgeTone.offline)
        : product.isLow
        ? OrdoBadge(l10n.goodsBadgeLow, tone: OrdoBadgeTone.warning)
        : OrdoBadge(l10n.goodsCount(product.onHand));
    return OrdoRow(
      leading: ProductPhoto(path: product.photoPath),
      title: product.name,
      subtitle: subtitle.isEmpty ? null : subtitle,
      onTap: onTap,
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (product.minPrice case final price?)
            Text(
              product.variantCount > 1
                  ? l10n.catalogPriceFrom(price.format())
                  : price.format(),
              style: OrdoTypography.head,
            ),
          const SizedBox(height: OrdoSpacing.xxs),
          badge,
        ],
      ),
    );
  }
}
