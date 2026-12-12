import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/mall_map_screen.dart';
import 'package:ordo/features/market/presentation/market_cards.dart';
import 'package:ordo/features/market/presentation/market_search_field.dart';
import 'package:ordo/features/market/presentation/market_shop_screen.dart';
import 'package:ordo/features/market/presentation/market_showcase.dart';
import 'package:ordo/features/market/presentation/market_ticker.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/trade_in_online_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Category { all, phones, accessories }

/// Главная маркета (F-11): поиск по всем витринам, открытая бронь,
/// что чаще ищут, оценка своего телефона и магазины.
class MarketHome extends ConsumerStatefulWidget {
  const new({
    this.onExit,
    this.account,
    this.onTorg,
    this.onCatalog,
    this.catalog = false,
    super.key,
  });

  /// Вкладка «Каталог»: сразу весь список с фильтрами, без витрины.
  final bool catalog;

  /// «Все» над каруселью.
  final VoidCallback? onCatalog;

  /// Плитка «Торг» на главной.
  final VoidCallback? onTorg;

  /// Продавец вернулся в свой магазин.
  final VoidCallback? onExit;

  /// Аватар справа от заголовка.
  final Widget? account;

  @override
  ConsumerState<MarketHome> createState() => _MarketHomeState();
}

class _MarketHomeState extends ConsumerState<MarketHome> {
  String _query = '';
  _Category _category = _Category.all;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQuery(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => setState(() => _query = value.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(marketSearchProvider(_query));
    final open = [
      for (final o
          in ref.watch(myOrdersProvider).value ?? const <MarketOrder>[])
        if (o.status.isOpen) o,
    ];
    final shops = switch (result) {
      AsyncData(:final value) => {for (final o in value) o.orgId}.length,
      _ => null,
    };
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () {
            ref.invalidate(myOrdersProvider);
            return ref.refresh(marketSearchProvider(_query).future);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.screen,
              OrdoSpacing.sm,
              OrdoSpacing.screen,
              OrdoSpacing.tabBarClearance,
            ),
            children: [
              MarketHeader(
                title: widget.catalog
                    ? l10n.marketTabCatalog
                    : l10n.marketHomeTitle,
                subtitle: shops == null || shops == 0 || _query.isNotEmpty
                    ? null
                    : l10n.marketOpenShops(shops),
                onExit: widget.onExit,
                account: widget.account,
              ),
              const SizedBox(height: OrdoSpacing.md),
              MarketSearchField(onChanged: _onQuery),
              if (open.isNotEmpty && _query.isEmpty && !widget.catalog) ...[
                const SizedBox(height: OrdoSpacing.lg),
                ActiveOrderCard(order: open.first),
              ],
              ...switch (result) {
                AsyncData(:final value) => _content(context, value),
                AsyncError(:final error) => [
                  MarketErrorView(
                    error: error,
                    onRetry: () => ref.invalidate(marketSearchProvider(_query)),
                  ),
                ],
                _ => [
                  const Padding(
                    padding: EdgeInsets.all(OrdoSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              },
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, List<MarketOffer> all) {
    final l10n = AppLocalizations.of(context);
    final offers = [
      for (final o in all)
        if (_category == _Category.all ||
            (_category == _Category.phones) == o.isSerial)
          o,
    ];
    final products = MarketProduct.group(offers);
    final shops = <String, List<MarketOffer>>{};
    for (final o in all) {
      (shops[o.orgId] ??= []).add(o);
    }
    final popular = MarketProduct.popular(products);
    // Фильтр товаров плиту не меняет: она про весь маркет.
    final everything = MarketProduct.popular(MarketProduct.group(all));
    // Снижение показываем, только если эта цена и правда лучшая в маркете.
    final drop = [
      for (final e
          in ref.watch(marketFeedProvider).value ?? const <MarketEvent>[])
        if (e.isDrop)
          for (final p in everything)
            if (p.best.variantId == e.variantId) (p, e.oldPrice),
    ].firstOrNull;
    final hero = drop?.$1 ?? everything.firstOrNull;
    final showcase = _query.isEmpty && !widget.catalog;
    return [
      if (showcase && hero != null) ...[
        const SizedBox(height: OrdoSpacing.md),
        MarketShopCircles(
          shops: [
            for (final e in shops.entries)
              (orgId: e.key, name: e.value.first.shopName),
          ],
        ),
        const SizedBox(height: OrdoSpacing.md),
        MarketHero(
          product: hero,
          oldPrice: drop?.$2,
          onTorg: widget.onTorg,
          onSell: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const TradeInOnlineScreen(),
            ),
          ),
        ),
        const MarketTicker(),
        Padding(
          padding: const EdgeInsets.only(top: OrdoSpacing.md),
          child: Row(
            children: [
              Expanded(
                child: Text(l10n.marketPickToday, style: OrdoTypography.title2),
              ),
              TextButton(
                onPressed: widget.onCatalog,
                child: Text(l10n.marketAll),
              ),
            ],
          ),
        ),
        MarketCarousel(products: popular.take(10).toList()),
      ],
      // Весь список — во вкладке «Каталог» и в результатах поиска.
      if (!showcase) ...[
        if (_query.isEmpty)
          const SizedBox(height: OrdoSpacing.md)
        else
          OrdoSectionHeader(l10n.marketResults),
        Wrap(
          spacing: OrdoSpacing.sm,
          children: [
            for (final c in _Category.values)
              OrdoChip(
                label: switch (c) {
                  _Category.all => l10n.marketAll,
                  _Category.phones => l10n.marketPhones,
                  _Category.accessories => l10n.marketAccessories,
                },
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              ),
          ],
        ),
        const SizedBox(height: OrdoSpacing.md),
        MarketProductList(products: _query.isEmpty ? popular : products),
      ],
      if (showcase && shops.isNotEmpty) ...[
        OrdoSectionHeader(
          l10n.marketShops,
          trailing: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const MallMapScreen()),
            ),
            child: Text(l10n.mallMap),
          ),
        ),
        OrdoGroup(
          margin: EdgeInsets.zero,
          children: [
            for (final entry in shops.entries)
              OrdoRow(
                leading: ShopAvatar(name: entry.value.first.shopName),
                title: entry.value.first.shopName,
                subtitle: {for (final o in entry.value) o.locationName}
                    .join(' · '),
                trailing: Text(
                  l10n.marketItems(
                    entry.value.fold(0, (sum, o) => sum + o.qty),
                  ),
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MarketShopScreen(
                      orgId: entry.key,
                      name: entry.value.first.shopName,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ];
  }
}
