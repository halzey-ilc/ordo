import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/features/catalog/presentation/stock_filters.dart';
import 'package:ordo/features/catalog/presentation/stock_insights.dart';
import 'package:ordo/features/catalog/presentation/stock_product_tile.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Действие из меню «+» на складе.
enum StockMenuAction {
  receive,
  photo,
  product,
  transfer,
  writeOff,
  count,
  excel,
}

/// «Склад»: поиск и фильтры всегда под рукой, редкие действия — в меню «+».
class CatalogScreen extends ConsumerWidget {
  const new({
    required this.onOpenProduct,
    required this.onAction,
    required this.onIncoming,
    this.onAnalytics,
    this.onScan,
    super.key,
  });

  final ValueChanged<String> onOpenProduct;

  /// Выбрали действие в меню «+».
  final ValueChanged<StockMenuAction> onAction;

  /// Товар в пути с другой точки: открыть приёмку.
  final VoidCallback onIncoming;

  /// Аналитика продаж: кнопка в шапке.
  final VoidCallback? onAnalytics;

  /// Сканер: найти телефон по IMEI.
  final VoidCallback? onScan;

  Future<void> _menu(
    BuildContext context, {
    required bool canEdit,
    required bool manager,
  }) async {
    final l10n = AppLocalizations.of(context);
    final action = await showOrdoMenu(
      context,
      title: l10n.stockMenuTitle,
      items: [
        OrdoMenuItem(
          value: StockMenuAction.receive,
          icon: OrdoIcons.moveToInboxOutlined,
          title: l10n.homeReceipt,
          subtitle: l10n.stockReceiveHint,
        ),
        OrdoMenuItem(
          value: StockMenuAction.photo,
          icon: OrdoIcons.photoCameraOutlined,
          title: l10n.photoReceiptTitle,
          subtitle: l10n.stockPhotoHint,
        ),
        if (canEdit)
          OrdoMenuItem(
            value: StockMenuAction.product,
            icon: OrdoIcons.add,
            title: l10n.catalogAddProduct,
            subtitle: l10n.stockProductHint,
          ),
        OrdoMenuItem(
          value: StockMenuAction.transfer,
          icon: OrdoIcons.localShippingOutlined,
          color: OrdoColors.accountCard,
          title: l10n.opsTransfer,
          subtitle: l10n.opsTransferHint,
        ),
        if (manager) ...[
          OrdoMenuItem(
            value: StockMenuAction.count,
            icon: OrdoIcons.factCheckOutlined,
            color: OrdoColors.success,
            title: l10n.opsCount,
            subtitle: l10n.opsCountHint,
          ),
          OrdoMenuItem(
            value: StockMenuAction.writeOff,
            icon: OrdoIcons.deleteOutline,
            danger: true,
            title: l10n.opsWriteOff,
            subtitle: l10n.opsWriteOffHint,
          ),
        ],
        OrdoMenuItem(
          value: StockMenuAction.excel,
          icon: OrdoIcons.tableChartOutlined,
          color: OrdoColors.offline,
          title: l10n.stockExcel,
          subtitle: l10n.stockExcelHint,
        ),
      ],
    );
    if (action != null) onAction(action);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final products = ref.watch(catalogProductsProvider);
    final canEdit = ref.watch(canEditCatalogProvider).value ?? false;
    final manager = ref.watch(isManagerProvider).value ?? false;
    final filter = ref.watch(catalogFilterStateProvider);
    final incoming = ref.watch(incomingTransfersProvider).value?.length ?? 0;
    final hasCategories =
        ref.watch(catalogCategoriesProvider).value?.isNotEmpty ?? false;
    final hasFilter =
        filter.categoryId != null ||
        filter.query.trim().isNotEmpty ||
        filter.stock != StockFilter.all;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: OrdoTabTitle(
                l10n.goodsTitle,
                actions: [
                  if (onAnalytics case final open? when canEdit)
                    StockAnalyticsButton(onPressed: open),
                  OrdoRoundButton(
                    icon: OrdoIcons.add,
                    label: l10n.stockMenuOpen,
                    onPressed: () =>
                        _menu(context, canEdit: canEdit, manager: manager),
                  ),
                ],
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
                child: SyncStatusBar(quiet: true),
              ),
            ),
            // Заголовок уезжает, поиск и фильтры остаются.
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedFilters(
                height: hasCategories ? 156 : 108,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OrdoSpacing.lg,
                      ),
                      child: OrdoSearchField(
                        hint: l10n.goodsSearchHint,
                        trailing: onScan == null
                            ? null
                            : IconButton(
                                tooltip: l10n.cashierScan,
                                onPressed: onScan,
                                icon: const Icon(
                                  OrdoIcons.qrCodeScanner,
                                  color: OrdoColors.primary,
                                ),
                              ),
                        onChanged: ref
                            .read(catalogFilterStateProvider.notifier)
                            .setQuery,
                      ),
                    ),
                    const SizedBox(height: OrdoSpacing.xs),
                    StockFilterBar(selected: filter.stock),
                    StockCategoryBar(canEdit: canEdit),
                  ],
                ),
              ),
            ),
            if (incoming > 0 && !hasFilter)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                  child: OrdoGroup(
                    children: [
                      OrdoRow(
                        leading: const OrdoIconTile(
                          OrdoIcons.localShippingOutlined,
                          color: OrdoColors.warning,
                        ),
                        title: l10n.opsIncomingCount(incoming),
                        subtitle: l10n.stockIncomingHint,
                        onTap: onIncoming,
                      ),
                    ],
                  ),
                ),
              ),
            // При поиске подсказки только мешают.
            if (canEdit && !hasFilter)
              const SliverToBoxAdapter(child: StockInsights()),
            ...switch (products) {
              AsyncData(value: final items) when items.isEmpty => [
                SliverToBoxAdapter(
                  child: hasFilter
                      ? OrdoEmptyState(
                          icon: OrdoIcons.search,
                          title: l10n.catalogNothingFound,
                        )
                      : OrdoEmptyState(
                          icon: OrdoIcons.inventory2Outlined,
                          title: l10n.goodsEmptyTitle,
                          message: l10n.goodsEmptyText,
                          actions: [
                            OrdoButton(
                              label: l10n.homeReceipt,
                              onPressed: () =>
                                  onAction(StockMenuAction.receive),
                            ),
                          ],
                        ),
                ),
              ],
              AsyncData(value: final items) => [
                const SliverToBoxAdapter(child: StockListHeader()),
                _ProductList(
                  // Список мягко проявляется при смене фильтра, но не на
                  // каждую букву поиска.
                  key: ValueKey((filter.stock, filter.categoryId)),
                  items: items,
                  onOpen: onOpenProduct,
                ),
              ],
              // Локальная база отвечает за миллисекунды: индикатор загрузки
              // только мелькал бы, поэтому до первых данных экран пуст.
              _ => const <Widget>[],
            },
            const SliverToBoxAdapter(
              child: SizedBox(height: OrdoSpacing.tabBarClearance),
            ),
          ],
        ),
      ),
    );
  }
}

/// Поиск и фильтры, прилипшие к верху.
class _PinnedFilters extends SliverPersistentHeaderDelegate {
  const new({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: OrdoColors.background,
          border: Border(
            bottom: BorderSide(
              color: overlaps ? OrdoColors.border : OrdoColors.transparent,
              width: 0.5,
            ),
          ),
        ),
        child: child,
      );

  @override
  bool shouldRebuild(_PinnedFilters old) =>
      old.height != height || old.child != child;
}

/// Строки строятся только видимые: каталог бывает на 10 000 товаров.
class _ProductList extends StatelessWidget {
  const new({required this.items, required this.onOpen, super.key});

  final List<CatalogProduct> items;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final list = SliverList.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final product = items[i];
        return OrdoGroupItem(
          key: ValueKey(product.id),
          index: i,
          count: items.length,
          child: StockProductTile(
            product: product,
            now: now,
            onTap: () => onOpen(product.id),
          ),
        );
      },
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: OrdoMotion.of(context, OrdoMotion.base),
      curve: OrdoMotion.curve,
      builder: (context, value, child) =>
          SliverOpacity(opacity: value, sliver: child),
      child: list,
    );
  }
}
