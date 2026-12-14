import 'dart:async';

import 'package:flutter/services.dart';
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
import 'package:ordo/features/market/presentation/torg_arena.dart';
import 'package:ordo/features/market/presentation/torg_ask_sheet.dart';
import 'package:ordo/features/market/presentation/torg_price_pick.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Живой торг: предложения магазинов приходят в течение минуты.
class TorgLiveScreen extends ConsumerStatefulWidget {
  const new({
    required this.requestId,
    required this.title,
    required this.kind,
    required this.tradeInValue,
    this.live = true,
    this.budget,
    super.key,
  });

  final String requestId;
  final String title;
  final TorgKind kind;

  /// Оценка своего телефона, если покупатель сдаёт его в зачёт.
  final Money? tradeInValue;

  /// Потолок покупателя: рядом с лучшей ценой видно выгоду.
  final Money? budget;

  /// `true` — только что запущен: идёт отсчёт минуты.
  final bool live;

  @override
  ConsumerState<TorgLiveScreen> createState() => _TorgLiveScreenState();
}

class _TorgLiveScreenState extends ConsumerState<TorgLiveScreen> {
  static const _duration = 60;
  List<TorgOffer> _offers = const [];
  Timer? _timer;
  int _left = _duration;
  int? _selected;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    if (!widget.live) _left = 0;
    unawaited(_load());
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_left > 0) setState(() => _left--);
      // Идёт раунд или ждём ответа на свою просьбу — спрашиваем чаще.
      final hot = _left > 0 || _offers.any((o) => o.waiting);
      if (t.tick % (hot ? 3 : 10) == 0) unawaited(_load());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final result = await ref
        .read(marketRepositoryProvider)
        .offers(widget.requestId);
    if (!mounted) return;
    if (result case Ok(:final value)) _tellAnswer(value);
    setState(() {
      switch (result) {
        case Ok(:final value):
          // Список пересортирован: выбранный магазин остаётся выбранным.
          final id = _chosen?.id;
          final at = value.indexWhere((o) => o.id == id);
          _selected = _selected == null || at < 0 ? null : at;
          _offers = value;
          _error = null;
        case Err(:final failure):
          _error = failure;
      }
    });
  }

  TorgOffer? get _chosen => _offers.elementAtOrNull(_selected ?? 0);

  /// Магазин ответил на просьбу: говорим сразу, покупатель мог отвлечься.
  void _tellAnswer(List<TorgOffer> next) {
    for (final was in _offers.where((o) => o.waiting)) {
      final now = next.where((o) => o.id == was.id && !o.waiting).firstOrNull;
      if (now == null) continue;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)
                  .torgGaveIn(now.shopName, now.price.format()),
            ),
          ),
        );
      return;
    }
  }

  Future<void> _ask(TorgOffer offer) async {
    final price = await showTorgAskSheet(
      context,
      offer: offer,
      kind: widget.kind,
      budget: widget.budget,
    );
    if (price == null || !mounted) return;
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .askPrice(offer.id, price);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result case Err(:final failure)) showMarketError(context, failure);
    await _load();
  }

  Future<void> _celebrate(TorgOffer offer) {
    final l10n = AppLocalizations.of(context);
    final tradeIn = widget.kind == TorgKind.tradeIn;
    return showOrdoCelebration(
      context,
      title: l10n.dealTitle,
      amount: offer.price.format(),
      item: [offer.item ?? widget.title, offer.shopName].join(' · '),
      note: tradeIn
          ? l10n.tradeInLocked(offer.shopName)
          : switch (offer.saved) {
              final s? => l10n.dealSaved(s.format()),
              null => null,
            },
      action: l10n.dealNext,
    );
  }

  Future<void> _accept(TorgOffer offer) async {
    setState(() => _busy = true);
    final repository = ref.read(marketRepositoryProvider);
    if (widget.kind == TorgKind.tradeIn || offer.variantId == null) {
      final result = await repository.acceptOffer(offer.id);
      if (!mounted) return;
      setState(() => _busy = false);
      switch (result) {
        case Ok():
          ref.invalidate(myRequestsProvider);
          _timer?.cancel();
          await _celebrate(offer);
          if (mounted) Navigator.of(context).pop();
        case Err(:final failure):
          showMarketError(context, failure);
      }
      return;
    }
    final result = await repository.placeOrder(
      MarketOffer(
        variantId: offer.variantId!,
        orgId: offer.orgId,
        shopName: offer.shopName,
        locationId: offer.locationId ?? '',
        locationName: offer.locationName ?? '',
        productName: offer.productName ?? '',
        variantName: offer.variantName ?? '',
        isSerial: true,
        price: offer.price,
        qty: 1,
      ),
      torgOfferId: offer.id,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        ref
          ..invalidate(myOrdersProvider)
          ..invalidate(myRequestsProvider);
        _timer?.cancel();
        await _celebrate(offer);
        if (!mounted) return;
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => OrderScreen(order: value)),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) =>
      // Фон тёмный: значки строки состояния светлые, иначе их не видно.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final done = _left == 0;
    final best = _offers.firstOrNull;
    final chosen = _chosen;
    final tradeIn = widget.kind == TorgKind.tradeIn;
    return TorgBackdrop(
      child: Scaffold(
        backgroundColor: OrdoColors.transparent,
        appBar: AppBar(
          backgroundColor: OrdoColors.transparent,
          foregroundColor: OrdoColors.torgText,
          centerTitle: true,
          leadingWidth: OrdoSizes.minTouchTarget + OrdoSpacing.md,
          leading: Padding(
            padding: const EdgeInsets.only(left: OrdoSpacing.md),
            child: OrdoCircleButton(
              dark: true,
              icon: OrdoIcons.chevronLeft,
              semanticLabel: l10n.chatBack,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          title: TorgPill(
            text: done ? l10n.torgDone : l10n.torgLive,
            live: !done,
          ),
          actions: [
            if (!done)
              Padding(
                padding: const EdgeInsets.only(right: OrdoSpacing.screen),
                child: TorgTimer(
                  progress: _left / _duration,
                  secondsLeft: _left,
                ),
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            TorgArena(
              shops: [for (final o in _offers) o.shopName],
              secondsLeft: _left,
            ),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: OrdoTypography.head.copyWith(color: OrdoColors.torgText),
            ),
            if (best != null) ...[
              Text(
                l10n.torgBestNow.toUpperCase(),
                textAlign: TextAlign.center,
                style: OrdoTypography.caption.copyWith(
                  color: OrdoColors.torgDim,
                  letterSpacing: 1.2,
                ),
              ),
              TorgPrice(price: best.price),
              if (widget.budget case final budget? when !tradeIn)
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: OrdoSpacing.xs),
                    padding: const EdgeInsets.symmetric(
                      horizontal: OrdoSpacing.md,
                      vertical: OrdoSpacing.xs,
                    ),
                    decoration: const BoxDecoration(
                      color: OrdoColors.torgSurfaceRaised,
                      borderRadius: OrdoRadii.pillAll,
                    ),
                    child: Text(
                      best.price.amountMinor <= budget.amountMinor
                          ? l10n.torgUnderBudget((budget - best.price).format())
                          : l10n.torgOverBudget((best.price - budget).format()),
                      textAlign: TextAlign.center,
                      style: OrdoTypography.label.copyWith(
                        color: best.price.amountMinor <= budget.amountMinor
                            ? OrdoColors.torgSuccess
                            : OrdoColors.torgDim,
                      ),
                    ),
                  ),
                ),
            ],
            const SizedBox(height: OrdoSpacing.lg),
            if (_error case final error?)
              Text(
                marketFailureText(l10n, error),
                style: OrdoTypography.body.copyWith(
                  color: OrdoColors.torgDanger,
                ),
              ),
            if (_offers.isEmpty && _error == null)
              Text(
                done ? l10n.torgNoOffers : l10n.torgWaiting,
                textAlign: TextAlign.center,
                style: OrdoTypography.body.copyWith(color: OrdoColors.torgDim),
              ),
            for (final (i, offer) in _offers.indexed)
              Padding(
                key: ValueKey(offer.id),
                padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                child: Pressable(
                  onPressed: () => setState(() => _selected = i),
                  child: TorgOfferFrame(
                    selected: i == (_selected ?? 0),
                    child: Row(
                      children: [
                        TorgShopDot(name: offer.shopName, best: offer == best),
                        const SizedBox(width: OrdoSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                [
                                  offer.shopName,
                                  ?offer.locationName,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrdoTypography.label.copyWith(
                                  color: OrdoColors.torgText,
                                ),
                              ),
                              Text(
                                // Подарок важнее повтора модели: она в шапке.
                                [
                                  if (offer.buyerPrice case final ask?
                                      when offer.waiting)
                                    l10n.torgAskWaiting(ask.format())
                                  else if (offer.perk case final perk?)
                                    '+ $perk'
                                  else
                                    ?offer.item,
                                  if (offer.byAgent) l10n.torgByAgent,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OrdoTypography.caption.copyWith(
                                  color: offer.perk == null && !offer.waiting
                                      ? OrdoColors.torgDim
                                      : OrdoColors.torgSignal,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: OrdoSpacing.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            OrdoPrice(
                              offer.price,
                              showUnit: false,
                              style: OrdoTypography.head.copyWith(
                                fontSize: offer == best ? 19 : 17,
                                color: offer == best
                                    ? OrdoColors.torgSignal
                                    : OrdoColors.torgText,
                              ),
                            ),
                            if (offer.saved case final saved?
                                when offer != best)
                              Text(
                                l10n.torgSaved(saved.format()),
                                style: OrdoTypography.caption.copyWith(
                                  color: OrdoColors.torgDim,
                                ),
                              ),
                            if (offer == best)
                              Text(
                                l10n.torgBest,
                                style: OrdoTypography.caption.copyWith(
                                  color: OrdoColors.torgSuccess,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        bottomNavigationBar: chosen == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(OrdoSpacing.screen),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.tradeInValue case final t? when !tradeIn)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: OrdoSpacing.sm,
                          ),
                          child: Text(
                            l10n.torgToPay((chosen.price - t).format()),
                            textAlign: TextAlign.center,
                            style: OrdoTypography.body.copyWith(
                              color: OrdoColors.torgText,
                            ),
                          ),
                        ),
                      OrdoButton(
                        shine: true,
                        label: tradeIn
                            ? l10n.tradeInLock
                            : l10n.torgTake(chosen.price.format()),
                        onPressed: _busy || chosen.status == 'accepted'
                            ? null
                            : () => _accept(chosen),
                      ),
                      const SizedBox(height: OrdoSpacing.lg),
                      if (chosen.status == 'offered' ||
                          chosen.status == 'countered') ...[
                        Center(
                          child: TorgChip(
                            label: tradeIn
                                ? l10n.torgAskMore
                                : l10n.torgAskCheaper,
                            onPressed: _busy ? null : () => _ask(chosen),
                          ),
                        ),
                        const SizedBox(height: OrdoSpacing.sm),
                      ],
                      Text(
                        done ? l10n.torgPick : l10n.torgWaitMore,
                        textAlign: TextAlign.center,
                        style: OrdoTypography.footnote.copyWith(
                          color: OrdoColors.torgDim,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
