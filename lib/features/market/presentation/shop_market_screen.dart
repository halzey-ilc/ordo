import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Магазин на маркете: брони покупателей, запросы Торга, витрина и агент.
class ShopMarketScreen extends ConsumerWidget {
  const new({required this.onOpenMarket, super.key});

  /// Посмотреть витрину глазами покупателя.
  final VoidCallback onOpenMarket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    if (location == null) {
      return const Scaffold(backgroundColor: OrdoColors.background);
    }
    final org = location.orgId;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: OrdoColors.background,
        appBar: AppBar(
          backgroundColor: OrdoColors.background,
          title: Text(l10n.shopMarketTitle, style: OrdoTypography.title),
          actions: [
            TextButton(
              onPressed: onOpenMarket,
              child: Text(l10n.shopMarketAsBuyer),
            ),
          ],
          bottom: TabBar(
            labelColor: OrdoColors.graphite,
            indicatorColor: OrdoColors.graphite,
            tabs: [
              Tab(text: l10n.shopMarketOrders),
              Tab(text: l10n.marketTorg),
              Tab(text: l10n.shopMarketSettings),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _Orders(orgId: org),
            _Requests(orgId: org, locationId: location.id),
            _Settings(orgId: org),
          ],
        ),
      ),
    );
  }
}

Widget _async<T>(
  AsyncValue<T> value,
  VoidCallback retry,
  Widget Function(T data) builder,
) => switch (value) {
  AsyncData(:final value) => builder(value),
  AsyncError(:final error) => MarketErrorView(error: error, onRetry: retry),
  _ => const Center(child: CircularProgressIndicator()),
};

class _Orders extends ConsumerWidget {
  const new({required this.orgId});

  final String orgId;

  Future<void> _set(
    BuildContext context,
    WidgetRef ref,
    ShopOrder order,
    OrderStatus status,
  ) async {
    final result = await ref
        .read(marketRepositoryProvider)
        .setOrderStatus(order.id, status);
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        ref.invalidate(shopOrdersProvider(orgId));
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _async(
      ref.watch(shopOrdersProvider(orgId)),
      () => ref.invalidate(shopOrdersProvider(orgId)),
      (orders) => RefreshIndicator(
        onRefresh: () => ref.refresh(shopOrdersProvider(orgId).future),
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            if (orders.isEmpty)
              Padding(
                padding: const EdgeInsets.all(OrdoSpacing.xl),
                child: Text(
                  l10n.shopMarketNoOrders,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
                ),
              ),
            for (final order in orders)
              Padding(
                padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                child: OrdoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              order.title,
                              style: OrdoTypography.label,
                            ),
                          ),
                          Text(
                            order.total.format(),
                            style: OrdoTypography.amountSmall,
                          ),
                        ],
                      ),
                      Text(
                        [
                          l10n.orderCodeLine(order.code),
                          ?order.locationName,
                          orderStatusText(l10n, order.status),
                        ].join(' · '),
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.muted,
                        ),
                      ),
                      if (order.status.isOpen)
                        Wrap(
                          spacing: OrdoSpacing.xs,
                          children: [
                            if (order.status == OrderStatus.newOrder)
                              TextButton(
                                onPressed: () => _set(
                                  context,
                                  ref,
                                  order,
                                  OrderStatus.ready,
                                ),
                                child: Text(l10n.shopMarketReady),
                              ),
                            TextButton(
                              onPressed: () => _set(
                                context,
                                ref,
                                order,
                                OrderStatus.completed,
                              ),
                              child: Text(l10n.shopMarketIssued),
                            ),
                            TextButton(
                              onPressed: () => _set(
                                context,
                                ref,
                                order,
                                OrderStatus.cancelled,
                              ),
                              child: Text(l10n.orderCancel),
                            ),
                            if (order.buyerPhone case final phone?)
                              TextButton(
                                onPressed: () => openWhatsApp(
                                  phone,
                                  l10n.shopMarketMessage(order.title),
                                ),
                                child: Text(l10n.shopMarketWrite),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Requests extends ConsumerWidget {
  const new({required this.orgId, required this.locationId});

  final String orgId;
  final String locationId;

  Future<void> _offer(
    BuildContext context,
    WidgetRef ref,
    ShopRequest request,
  ) async {
    StockVariant? variant;
    if (request.kind == TorgKind.buy) {
      variant = await showVariantPicker(context);
      if (variant == null || !context.mounted) return;
    }
    final offer = await showDialog<(int, String)>(
      context: context,
      builder: (_) => _OfferDialog(request: request, variant: variant),
    );
    if (offer == null || !context.mounted) return;
    final price = parseSom('${offer.$1}');
    if (price == null) return;
    final result = await ref
        .read(marketRepositoryProvider)
        .makeOffer(
          requestId: request.id,
          orgId: orgId,
          price: price,
          variantId: variant?.variantId,
          locationId: variant == null ? null : locationId,
          perk: offer.$2,
        );
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        ref.invalidate(shopRequestsProvider(orgId));
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _async(
      ref.watch(shopRequestsProvider(orgId)),
      () => ref.invalidate(shopRequestsProvider(orgId)),
      (requests) => RefreshIndicator(
        onRefresh: () => ref.refresh(shopRequestsProvider(orgId).future),
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            if (requests.isEmpty)
              Padding(
                padding: const EdgeInsets.all(OrdoSpacing.xl),
                child: Text(
                  l10n.shopMarketNoRequests,
                  textAlign: TextAlign.center,
                  style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
                ),
              ),
            for (final r in requests)
              Padding(
                padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                child: OrdoCard(
                  onTap: r.status == 'open'
                      ? () => _offer(context, ref, r)
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(
                            r.kind == TorgKind.tradeIn
                                ? Icons.swap_horiz
                                : Icons.local_offer_outlined,
                            size: 18,
                          ),
                          const SizedBox(width: OrdoSpacing.xs),
                          Expanded(
                            child: Text(r.text, style: OrdoTypography.label),
                          ),
                        ],
                      ),
                      const SizedBox(height: OrdoSpacing.xs),
                      Wrap(
                        spacing: OrdoSpacing.xs,
                        runSpacing: OrdoSpacing.xs,
                        children: [
                          if (r.target case final t?)
                            Tag(
                              l10n.torgUpTo(t.format()),
                              color: OrdoColors.info,
                            ),
                          if (r.myPrice case final p?)
                            Tag(
                              l10n.shopMarketOurPrice(p.format()),
                              color: r.leading
                                  ? OrdoColors.success
                                  : OrdoColors.warning,
                            ),
                          if (r.bestPrice case final b? when !r.leading)
                            Tag(
                              l10n.shopMarketBest(b.format()),
                              color: OrdoColors.muted,
                            ),
                          if (r.myStatus == 'accepted') Tag(l10n.shopMarketWon),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OfferDialog extends StatefulWidget {
  const new({required this.request, required this.variant});

  final ShopRequest request;
  final StockVariant? variant;

  @override
  State<_OfferDialog> createState() => _OfferDialogState();
}

class _OfferDialogState extends State<_OfferDialog> {
  late final _price = TextEditingController(
    text: switch (widget.variant) {
      final v? => '${v.salePrice.amountMinor ~/ 100}',
      null => '',
    },
  );
  final _perk = TextEditingController();

  @override
  void dispose() {
    _price.dispose();
    _perk.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.variant?.title ?? widget.request.text),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OrdoTextField(
            label: widget.request.kind == TorgKind.tradeIn
                ? l10n.tradeInValuation
                : l10n.cashierPriceLabel,
            controller: _price,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            autofocus: true,
          ),
          if (widget.variant case final v?)
            Padding(
              padding: const EdgeInsets.only(top: OrdoSpacing.xs),
              child: Text(
                l10n.unitMin(v.minPrice.format()),
                style: OrdoTypography.caption,
              ),
            ),
          const SizedBox(height: OrdoSpacing.sm),
          OrdoTextField(label: l10n.shopMarketPerk, controller: _perk),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        TextButton(
          onPressed: () {
            final value = int.tryParse(_price.text);
            if (value == null || value <= 0) return;
            Navigator.of(context).pop((value, _perk.text.trim()));
          },
          child: Text(l10n.shopMarketSend),
        ),
      ],
    );
  }
}

class _Settings extends ConsumerStatefulWidget {
  const new({required this.orgId});

  final String orgId;

  @override
  ConsumerState<_Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<_Settings> {
  MarketSettings? _draft;
  final _gift = TextEditingController();

  @override
  void dispose() {
    _gift.dispose();
    super.dispose();
  }

  Future<void> _save(MarketSettings settings) async {
    setState(() => _draft = settings);
    final result = await ref
        .read(marketRepositoryProvider)
        .saveSettings(widget.orgId, settings);
    if (!mounted) return;
    if (result case Err(:final failure)) {
      showMarketError(context, failure);
      ref.invalidate(marketSettingsProvider(widget.orgId));
      setState(() => _draft = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _async(
      ref.watch(marketSettingsProvider(widget.orgId)),
      () => ref.invalidate(marketSettingsProvider(widget.orgId)),
      (loaded) {
        final s = _draft ?? loaded;
        if (_draft == null && _gift.text != (s.gift ?? '')) {
          _gift.text = s.gift ?? '';
        }
        return ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            Container(
              padding: const EdgeInsets.all(OrdoSpacing.lg),
              decoration: const BoxDecoration(
                color: OrdoColors.graphite,
                borderRadius: OrdoRadii.xlAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.showcaseEnabled
                        ? l10n.shopMarketShowcaseOn
                        : l10n.shopMarketShowcaseOff,
                    style: OrdoTypography.title.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.xs),
                  Text(
                    l10n.shopMarketStats(s.ordersToday, s.soldWeek),
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.xs),
                  Text(
                    l10n.shopMarketAutoHint,
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.shopMarketShowcase, style: OrdoTypography.label),
              value: s.showcaseEnabled,
              onChanged: (v) => _save(s.copyWith(showcaseEnabled: v)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.shopMarketAgent, style: OrdoTypography.label),
              subtitle: Text(l10n.shopMarketAgentHint),
              value: s.agentEnabled,
              onChanged: (v) => _save(s.copyWith(agentEnabled: v)),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.shopMarketDiscount(s.maxDiscountPct),
              style: OrdoTypography.label,
            ),
            Slider(
              value: s.maxDiscountPct.toDouble(),
              max: 15,
              divisions: 15,
              activeColor: OrdoColors.graphite,
              onChanged: (v) => setState(
                () => _draft = s.copyWith(maxDiscountPct: v.round()),
              ),
              onChangeEnd: (v) => _save(s.copyWith(maxDiscountPct: v.round())),
            ),
            Text(
              l10n.shopMarketNeverBelowMin,
              style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoTextField(
              label: l10n.shopMarketGift,
              hint: l10n.shopMarketGiftHint,
              controller: _gift,
              onSubmitted: (v) => _save(s.copyWith(gift: v.trim())),
            ),
          ],
        );
      },
    );
  }
}
