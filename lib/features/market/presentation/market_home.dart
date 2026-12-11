import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_cards.dart';
import 'package:ordo/features/market/presentation/market_shop_screen.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/torg_screens.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Category { all, phones, accessories }

/// Главная маркета (F-11): поиск по всем витринам, открытая бронь,
/// что чаще ищут, оценка своего телефона и магазины.
class MarketHome extends ConsumerStatefulWidget {
  const new({this.onExit, super.key});

  /// Продавец вернулся в свой магазин.
  final VoidCallback? onExit;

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
              MarketHeader(title: l10n.marketFind, onExit: widget.onExit),
              const SizedBox(height: OrdoSpacing.md),
              _SearchField(onChanged: _onQuery),
              if (shops != null && shops > 0) ...[
                const SizedBox(height: OrdoSpacing.sm),
                Text(
                  l10n.marketLiveStock(shops),
                  style: OrdoTypography.footnote.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ],
              if (open.isNotEmpty && _query.isEmpty) ...[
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
    return [
      OrdoSectionHeader(
        _query.isEmpty ? l10n.marketPopular : l10n.marketResults,
      ),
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
      MarketProductList(
        products: _query.isEmpty ? MarketProduct.popular(products) : products,
      ),
      if (_query.isEmpty) ...[
        OrdoSectionHeader(l10n.marketSellOwn),
        OrdoGroup(
          margin: EdgeInsets.zero,
          children: [
            OrdoRow(
              leading: const OrdoIconTile(
                Icons.swap_horiz,
                color: OrdoColors.accent,
                iconColor: OrdoColors.graphite,
              ),
              title: l10n.marketTradeInTitle,
              subtitle: l10n.marketTradeInHint,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const TradeInOnlineScreen(),
                ),
              ),
            ),
          ],
        ),
      ],
      if (_query.isEmpty && shops.isNotEmpty) ...[
        OrdoSectionHeader(l10n.marketShops),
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

/// Белое поле «Что ищете?» на сером фоне.
class _SearchField extends StatelessWidget {
  const new({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    textInputAction: TextInputAction.search,
    style: OrdoTypography.body,
    decoration: InputDecoration(
      hintText: AppLocalizations.of(context).marketSearchHint,
      prefixIcon: const Icon(Icons.search, color: OrdoColors.muted),
      filled: true,
      fillColor: OrdoColors.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: OrdoSpacing.md),
      border: const OutlineInputBorder(
        borderRadius: OrdoRadii.lgAll,
        borderSide: BorderSide.none,
      ),
    ),
    onChanged: onChanged,
  );
}
