import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/team/team.dart' show QrCodeView;
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _Category { all, phones, accessories }

/// Главная маркета: поиск по всем витринам, товары рядом, магазины.
class MarketHome extends ConsumerStatefulWidget {
  const new({required this.onTorg, this.onExit, super.key});

  final VoidCallback onTorg;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(marketSearchProvider(_query));
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(marketSearchProvider(_query).future),
          child: ListView(
            padding: const EdgeInsets.all(OrdoSpacing.screen),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('ordo market', style: OrdoTypography.headline),
                  ),
                  if (widget.onExit case final exit?)
                    TextButton(onPressed: exit, child: Text(l10n.marketMyShop)),
                ],
              ),
              const SizedBox(height: OrdoSpacing.md),
              TextField(
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.marketSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: OrdoColors.surface,
                  border: const OutlineInputBorder(
                    borderRadius: OrdoRadii.lgAll,
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (value) {
                  _debounce?.cancel();
                  _debounce = Timer(
                    const Duration(milliseconds: 350),
                    () => setState(() => _query = value.trim()),
                  );
                },
              ),
              const SizedBox(height: OrdoSpacing.sm),
              Wrap(
                spacing: OrdoSpacing.xs,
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
              _TorgBanner(onTap: widget.onTorg),
              const SizedBox(height: OrdoSpacing.lg),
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
    if (products.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(OrdoSpacing.xl),
          child: Text(
            l10n.marketNothing,
            textAlign: TextAlign.center,
            style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
          ),
        ),
      ];
    }
    return [
      Text(l10n.marketAvailableNow, style: OrdoTypography.subtitle),
      const SizedBox(height: OrdoSpacing.sm),
      for (final product in products) ...[
        _ProductCard(product: product),
        const SizedBox(height: OrdoSpacing.sm),
      ],
      if (_query.isEmpty && shops.isNotEmpty) ...[
        const SizedBox(height: OrdoSpacing.md),
        Text(l10n.marketShops, style: OrdoTypography.subtitle),
        const SizedBox(height: OrdoSpacing.sm),
        for (final entry in shops.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
            child: OrdoCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MarketShopScreen(
                    orgId: entry.key,
                    name: entry.value.first.shopName,
                  ),
                ),
              ),
              child: Row(
                children: [
                  ShopAvatar(name: entry.value.first.shopName),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.value.first.shopName,
                          style: OrdoTypography.label,
                        ),
                        Text(
                          [
                            ...{for (final o in entry.value) o.locationName},
                          ].join(' · '),
                          style: OrdoTypography.caption.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.marketItems(
                      entry.value.fold(0, (sum, o) => sum + o.qty),
                    ),
                    style: OrdoTypography.caption,
                  ),
                ],
              ),
            ),
          ),
      ],
    ];
  }
}

class _TorgBanner extends StatelessWidget {
  const new({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Pressable(
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(OrdoSpacing.lg),
        decoration: const BoxDecoration(
          color: OrdoColors.graphite,
          borderRadius: OrdoRadii.xlAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.torgBannerTitle,
                    style: OrdoTypography.subtitle.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.xxs),
                  Text(
                    l10n.torgBannerText,
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: OrdoColors.accent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic_none, color: OrdoColors.graphite),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const new({required this.product});

  final MarketProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return OrdoCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MarketProductScreen(product: product),
        ),
      ),
      child: Row(
        children: [
          if (product.photoPath case final path?)
            ProductPhoto(path: path)
          else
            ItemIcon(serial: product.best.isSerial),
          const SizedBox(width: OrdoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.title, style: OrdoTypography.label),
                Text(
                  l10n.marketCompare(product.shops, product.qty),
                  style: OrdoTypography.caption.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (product.offers.length > 1)
                Text(l10n.marketFrom, style: OrdoTypography.caption),
              Text(
                product.best.price.format(),
                style: OrdoTypography.amountSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Товар: где купить рядом, цены магазинов, покупка.
class MarketProductScreen extends ConsumerStatefulWidget {
  const new({required this.product, super.key});

  final MarketProduct product;

  @override
  ConsumerState<MarketProductScreen> createState() =>
      _MarketProductScreenState();
}

class _MarketProductScreenState extends ConsumerState<MarketProductScreen> {
  int _selected = 0;
  bool _busy = false;

  Future<void> _buy() async {
    setState(() => _busy = true);
    final offer = widget.product.offers[_selected];
    final result = await ref.read(marketRepositoryProvider).placeOrder(offer);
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
    final selected = product.offers[_selected];
    final monthly = selected.price.amountMinor ~/ 12;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(backgroundColor: OrdoColors.background),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          Center(child: ItemIcon(serial: product.best.isSerial, size: 120)),
          const SizedBox(height: OrdoSpacing.lg),
          Text(product.best.productName, style: OrdoTypography.headline),
          if (product.best.variantName.isNotEmpty)
            Text(product.best.variantName, style: OrdoTypography.body),
          Text(
            l10n.marketCompare(product.shops, product.qty),
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          Text(l10n.marketWhereToBuy, style: OrdoTypography.subtitle),
          const SizedBox(height: OrdoSpacing.sm),
          for (final (i, offer) in product.offers.indexed) ...[
            OrdoCard(
              onTap: () => setState(() => _selected = i),
              child: Row(
                children: [
                  Icon(
                    i == _selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(offer.shopName, style: OrdoTypography.label),
                        Text(
                          [
                            offer.locationAddress ?? offer.locationName,
                            if (offer.warrantyMonths case final m? when m > 0)
                              l10n.marketWarranty(m),
                          ].join(' · '),
                          style: OrdoTypography.caption.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        offer.price.format(),
                        style: OrdoTypography.amountSmall,
                      ),
                      Tag(
                        stockTag(l10n, offer.qty),
                        color: offer.qty <= 2
                            ? OrdoColors.warning
                            : OrdoColors.success,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
          ],
          if (selected.price.amountMinor >= 1000000)
            OrdoCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.marketInstallment,
                      style: OrdoTypography.label,
                    ),
                  ),
                  Text(
                    l10n.marketPerMonth(
                      Money(monthly, selected.price.currency).format(),
                    ),
                    style: OrdoTypography.amountSmall,
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          child: OrdoButton(
            label: l10n.marketBuy(selected.price.format()),
            onPressed: _busy ? null : _buy,
          ),
        ),
      ),
    );
  }
}

/// Витрина одного магазина.
class MarketShopScreen extends ConsumerWidget {
  const new({required this.orgId, required this.name, super.key});

  final String orgId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(shopShowcaseProvider(orgId));
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(name, style: OrdoTypography.title),
      ),
      body: switch (result) {
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            OrdoCard(
              child: Row(
                children: [
                  ShopAvatar(name: name, highlight: true),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: OrdoTypography.title),
                        for (final address in {
                          for (final o in value)
                            o.locationAddress ?? o.locationName,
                        })
                          Text(
                            address,
                            style: OrdoTypography.caption.copyWith(
                              color: OrdoColors.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            Text(
              l10n.marketShopItems(value.fold(0, (s, o) => s + o.qty)),
              style: OrdoTypography.subtitle,
            ),
            const SizedBox(height: OrdoSpacing.sm),
            for (final product in MarketProduct.group(value)) ...[
              _ProductCard(product: product),
              const SizedBox(height: OrdoSpacing.sm),
            ],
          ],
        ),
        AsyncError(:final error) => MarketErrorView(
          error: error,
          onRetry: () => ref.invalidate(shopShowcaseProvider(orgId)),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Код брони крупно и QR: продавец сверяет его при выдаче.
class OrderCode extends StatelessWidget {
  const new({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        width: 160,
        height: 160,
        child: QrCodeView(data: 'ordo:order:$code', size: 160),
      ),
      const SizedBox(height: OrdoSpacing.sm),
      Text(code, style: OrdoTypography.headline.copyWith(letterSpacing: 8)),
    ],
  );
}
