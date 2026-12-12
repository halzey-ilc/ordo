import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/catalog/presentation/category_dialog.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Аналитика» в шапке склада.
class StockAnalyticsButton extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    child: Container(
      height: OrdoSizes.controlSmall,
      padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            OrdoIcons.barChartRounded,
            size: 18,
            color: OrdoColors.primary,
          ),
          const SizedBox(width: OrdoSpacing.xs),
          Text(
            AppLocalizations.of(context).goodsAnalytics,
            style: OrdoTypography.label.copyWith(color: OrdoColors.primary),
          ),
        ],
      ),
    ),
  );
}

/// Все · Мало · Залежался · Trade-in · В наличии, с числом товаров.
class StockFilterBar extends ConsumerWidget {
  const new({required this.selected, super.key});

  final StockFilter selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.read(catalogFilterStateProvider.notifier);
    final counts = ref.watch(stockFilterCountsProvider);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
        children: [
          for (final value in StockFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: OrdoSpacing.sm),
              child: OrdoChip(
                label: switch (value) {
                  StockFilter.all => l10n.goodsFilterAll,
                  StockFilter.low => l10n.goodsFilterLow,
                  StockFilter.stale => l10n.goodsFilterStale,
                  StockFilter.tradeIn => l10n.goodsFilterTradeIn,
                  StockFilter.inStock => l10n.goodsFilterInStock,
                },
                count: counts[value],
                selected: selected == value,
                onSelected: (_) => filter.setStock(value),
              ),
            ),
        ],
      ),
    );
  }
}

/// Категории магазина. Без категорий строки нет: создать первую можно
/// в карточке товара.
class StockCategoryBar extends ConsumerWidget {
  const new({required this.canEdit, super.key});

  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(catalogCategoriesProvider).value ?? const [];
    if (categories.isEmpty) return const SizedBox.shrink();
    final selected = ref.watch(
      catalogFilterStateProvider.select((f) => f.categoryId),
    );
    final filter = ref.read(catalogFilterStateProvider.notifier);
    return SizedBox(
      height: 48,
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
              icon: const Icon(OrdoIcons.add),
            ),
          ],
        ],
      ),
    );
  }
}
