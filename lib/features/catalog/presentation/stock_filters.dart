import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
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

/// Одна строка фильтров: слева категория со списком, дальше состояния с
/// числом товаров. Повторное касание снимает фильтр, поэтому «Все» не нужно.
class StockFilterBar extends ConsumerWidget {
  const new({required this.canEdit, super.key});

  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      catalogFilterStateProvider.select((f) => f.stock),
    );
    final counts = ref.watch(stockFilterCountsProvider);
    final hasCategories =
        ref.watch(catalogCategoriesProvider).value?.isNotEmpty ?? false;
    return SizedBox(
      height: OrdoSizes.minTouchTarget,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
        children: [
          if (hasCategories) ...[
            _CategoryPicker(canEdit: canEdit),
            const _Divider(),
          ],
          for (final value in StockFilter.values)
            // Пустой фильтр никуда не ведёт — не показываем.
            if (value != StockFilter.all &&
                ((counts[value] ?? 0) > 0 || value == selected))
              Padding(
                padding: const EdgeInsets.only(right: OrdoSpacing.sm),
                child: OrdoChip(
                  label: switch (value) {
                    StockFilter.all => '',
                    StockFilter.low => l10n.goodsFilterLow,
                    StockFilter.stale => l10n.goodsFilterStale,
                    StockFilter.tradeIn => l10n.goodsFilterTradeIn,
                    StockFilter.inStock => l10n.goodsFilterInStock,
                  },
                  count: counts[value] ?? 0,
                  selected: value == selected,
                  onSelected: (on) => ref
                      .read(catalogFilterStateProvider.notifier)
                      .setStock(on ? value : StockFilter.all),
                ),
              ),
        ],
      ),
    );
  }
}

/// Категория и состояние — разные вопросы: между ними тонкая черта.
class _Divider extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 1,
      height: OrdoSizes.icon,
      margin: const EdgeInsets.only(right: OrdoSpacing.sm),
      color: OrdoColors.border,
    ),
  );
}

/// «Все категории ▾»: список с числом товаров открывается снизу.
class _CategoryPicker extends ConsumerWidget {
  const new({required this.canEdit});

  final bool canEdit;

  static const _all = 'all';
  static const _create = 'new';

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final products = ref.read(catalogAllProvider).value ?? const [];
    final selected = ref.read(catalogFilterStateProvider).categoryId;
    final counts = <String?, int>{};
    for (final p in products) {
      counts[p.categoryId] = (counts[p.categoryId] ?? 0) + 1;
    }
    OrdoMenuItem<String> item(String id, String name, int count) {
      final current = id == (selected ?? _all);
      return OrdoMenuItem(
        value: id,
        icon: current ? OrdoIcons.check : OrdoIcons.inventory2Outlined,
        color: current ? OrdoColors.success : OrdoColors.primary,
        title: name,
        subtitle: l10n.goodsCategoryCount(count),
      );
    }

    final picked = await showOrdoMenu(
      context,
      title: l10n.goodsCategoryTitle,
      items: [
        item(_all, l10n.catalogAllCategories, products.length),
        for (final c
            in ref.read(catalogCategoriesProvider).value ?? const <Category>[])
          item(c.id, c.name, counts[c.id] ?? 0),
        if (canEdit)
          OrdoMenuItem(
            value: _create,
            icon: OrdoIcons.add,
            color: OrdoColors.offline,
            title: l10n.catalogNewCategory,
          ),
      ],
    );
    if (picked == null || !context.mounted) return;
    if (picked == _create) {
      await showNewCategoryDialog(context, ref);
      return;
    }
    ref
        .read(catalogFilterStateProvider.notifier)
        .setCategory(picked == _all ? null : picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final id = ref.watch(
      catalogFilterStateProvider.select((f) => f.categoryId),
    );
    final name = ref
        .watch(catalogCategoriesProvider)
        .value
        ?.where((c) => c.id == id)
        .firstOrNull
        ?.name;
    final active = name != null;
    final ink = active ? OrdoColors.onGraphite : OrdoColors.primary;
    return Semantics(
      button: true,
      child: Pressable(
        onPressed: () => _open(context, ref),
        child: Padding(
          padding: const EdgeInsets.only(
            top: OrdoSpacing.xs,
            bottom: OrdoSpacing.xs,
            right: OrdoSpacing.sm,
          ),
          child: AnimatedContainer(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            curve: OrdoMotion.curve,
            height: OrdoSizes.compactControl,
            padding: const EdgeInsets.only(
              left: OrdoSpacing.lg,
              right: OrdoSpacing.md,
            ),
            decoration: BoxDecoration(
              color: active ? OrdoColors.primary : OrdoColors.primaryContainer,
              borderRadius: OrdoRadii.pillAll,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name ?? l10n.catalogAllCategories,
                  style: OrdoTypography.label.copyWith(color: ink),
                ),
                const SizedBox(width: OrdoSpacing.xs),
                Icon(OrdoIcons.expandMore, size: 20, color: ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
