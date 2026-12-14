import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/torg_haggle.dart';
import 'package:ordo/features/market/presentation/haggle_parts.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/torg_arena.dart';
import 'package:ordo/features/market/presentation/torg_desk.dart';
import 'package:ordo/features/market/presentation/torg_price_pick.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Стол торга продавца: что просит покупатель, наша цена и ответ одной
/// кнопкой.
class HaggleScreen extends ConsumerStatefulWidget {
  const new({required this.requestId, super.key});

  final String requestId;

  @override
  ConsumerState<HaggleScreen> createState() => _HaggleScreenState();
}

class _HaggleScreenState extends ConsumerState<HaggleScreen> {
  /// Пока продавец за столом, ответ покупателя нужен быстро.
  static const _period = Duration(seconds: 4);

  Timer? _timer;
  Money? _price;
  StockVariant? _variant;
  var _gift = false;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_period, (_) {
      final org = ref.read(currentLocationProvider)?.orgId;
      if (org != null) ref.invalidate(shopRequestsProvider(org));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pick() async {
    final variant = await showVariantPicker(context);
    if (variant == null || !mounted) return;
    setState(() {
      _variant = variant;
      _price = variant.salePrice;
    });
  }

  Future<void> _ownPrice(Money? initial) async {
    final price = await showTorgPriceDialog(
      context,
      title: AppLocalizations.of(context).haggleYours,
      initial: initial,
    );
    if (price != null && mounted) setState(() => _price = price);
  }

  Future<void> _send(ShopRequest request, Money price, String? gift) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await ref
        .read(torgDeskProvider.notifier)
        .answer(
          request,
          price,
          variantId: _variant?.variantId,
          perk: _gift ? gift : null,
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result.isOk) _price = null;
    });
    switch (result) {
      case Ok():
        unawaited(HapticFeedback.lightImpact());
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.haggleSent(price.format()))),
          );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Продавец уже за этим столом: карточка поверх него лишняя.
    ref.listen(torgDeskProvider.select((d) => d.notice?.id), (_, id) {
      if (id == widget.requestId) ref.read(torgDeskProvider.notifier).seen();
    });
    final org = ref.watch(currentLocationProvider)?.orgId;
    final requests = org == null ? null : ref.watch(shopRequestsProvider(org));
    final request = requests?.value
        ?.where((r) => r.id == widget.requestId)
        .firstOrNull;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: TorgBackdrop(
        child: request == null
            ? _Empty(
                error: switch (requests) {
                  AsyncError(:final error) => error,
                  AsyncData() => const MarketRequestClosed(),
                  _ => null,
                },
              )
            : _table(request, org!),
      ),
    );
  }

  Widget _table(ShopRequest original, String org) {
    final l10n = AppLocalizations.of(context);
    final picked = _variant;
    final manager = ref.watch(isManagerProvider).value ?? false;
    final haggle = TorgHaggle(original, manager: manager);
    final floor = haggle.buying || manager
        ? null
        : picked?.minPrice ?? original.minPrice;
    final list = picked?.salePrice ?? original.salePrice;
    final open = original.open && !original.won;
    final needsItem =
        !haggle.buying && picked == null && original.variantId == null;
    final price = _price ?? haggle.start;
    final gift = ref.watch(marketSettingsProvider(org)).value?.gift?.trim();
    final allowed =
        price != null && price.isPositive && (floor == null || price >= floor);

    return Scaffold(
      backgroundColor: OrdoColors.transparent,
      appBar: haggleBar(context, switch (original) {
        _ when !open => l10n.haggleClosed,
        _ when original.needsAnswer || original.myPrice == null =>
          l10n.haggleTurnOurs,
        _ => l10n.haggleTurnTheirs,
      }, live: open && original.needsAnswer),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          Text(
            picked?.title ?? original.myProduct ?? original.title,
            textAlign: TextAlign.center,
            style: OrdoTypography.title2.copyWith(color: OrdoColors.torgText),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          HaggleWish(request: original),
          const SizedBox(height: OrdoSpacing.sm),
          HagglePrices(request: original),
          const SizedBox(height: OrdoSpacing.xl),
          if (open && needsItem) ...[
            Text(
              l10n.hagglePickHint,
              textAlign: TextAlign.center,
              style: OrdoTypography.body.copyWith(color: OrdoColors.torgDim),
            ),
          ] else if (open) ...[
            HaggleDial(
              price: price,
              softer: price == null
                  ? null
                  : switch (haggle.softer(price)) {
                      final next? when floor == null || next >= floor => next,
                      _ => null,
                    },
              harder: price == null ? null : haggle.harder(price),
              onChanged: (p) => setState(() => _price = p),
              onEdit: () => _ownPrice(price),
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              switch ((price, list)) {
                (_, _) when !allowed && floor != null => l10n.haggleFloor(
                  floor.format(),
                ),
                (final p?, final l?) when !haggle.buying && l > p =>
                  l10n.haggleDiscount((l - p).format()),
                (final p?, final l?) when !haggle.buying && l == p =>
                  l10n.haggleFull,
                _ => '',
              },
              textAlign: TextAlign.center,
              style: OrdoTypography.label.copyWith(
                color: allowed ? OrdoColors.torgDim : OrdoColors.torgDanger,
              ),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            TorgPriceChips(
              prices: haggle.quick,
              selected: price,
              onSelected: (p) => setState(() => _price = p),
              onOwn: () => _ownPrice(price),
            ),
            if (gift != null && gift.isNotEmpty && !haggle.buying) ...[
              const SizedBox(height: OrdoSpacing.sm),
              Center(
                child: TorgChip(
                  label: l10n.haggleGift(gift),
                  selected: _gift,
                  onPressed: () => setState(() => _gift = !_gift),
                ),
              ),
            ],
          ],
        ],
      ),
      bottomNavigationBar: !open
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.screen),
                child: needsItem
                    ? OrdoButton(label: l10n.hagglePickItem, onPressed: _pick)
                    : OrdoButton(
                        shine: true,
                        loading: _busy,
                        label: switch (price) {
                          null => l10n.haggleEditPrice,
                          final p when p == original.buyerPrice =>
                            l10n.haggleGive(p.format()),
                          final p when p == original.myPrice =>
                            original.awaitingApproval
                                ? l10n.haggleGive(p.format())
                                : l10n.haggleHold(p.format()),
                          final p => l10n.haggleOffer(p.format()),
                        },
                        onPressed: switch (price) {
                          null => () => _ownPrice(null),
                          _ when _busy || !allowed => null,
                          // Ту же цену повторять незачем, пока ход не наш.
                          final p
                              when p == original.myPrice &&
                                  !original.needsAnswer &&
                                  !_gift =>
                            null,
                          final p => () => _send(original, p, gift),
                        },
                      ),
              ),
            ),
    );
  }
}

class _Empty extends StatelessWidget {
  const new({required this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.transparent,
      appBar: haggleBar(context, l10n.chatTorg),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.xl),
          child: Text(
            switch (error) {
              null => '',
              MarketRequestClosed() => l10n.haggleGone,
              final e => marketFailureText(l10n, e),
            },
            textAlign: TextAlign.center,
            style: OrdoTypography.body.copyWith(color: OrdoColors.torgDim),
          ),
        ),
      ),
    );
  }
}
