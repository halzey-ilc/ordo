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
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ordo Торг: покупатель говорит, что ищет, магазины торгуются.
class TorgScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TorgScreen> createState() => _TorgScreenState();
}

class _TorgScreenState extends ConsumerState<TorgScreen> {
  final _text = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final draft = TorgDraft.parse(_text.text);
    if (draft.isEmpty) return;
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .createRequest(draft);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        _text.clear();
        ref.invalidate(myRequestsProvider);
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TorgLiveScreen(
              requestId: value,
              title: draft.model ?? draft.text,
              kind: TorgKind.buy,
              tradeInValue: null,
            ),
          ),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) =>
      // Торг — тёмное «табло»: значки строки состояния светлые.
      AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Builder(builder: _build),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = TorgDraft.parse(_text.text);
    final requests = ref.watch(myRequestsProvider).value ?? const [];
    return Scaffold(
      backgroundColor: OrdoColors.torgBackground,
      body: SafeArea(
        bottom: false,
        child: ListView(
          // Снизу висит плавающая панель вкладок маркета.
          padding: const EdgeInsets.fromLTRB(
            OrdoSpacing.screen,
            OrdoSpacing.screen,
            OrdoSpacing.screen,
            OrdoSpacing.tabBarClearance,
          ),
          children: [
            Text(
              'ordo торг',
              style: OrdoTypography.largeTitle.copyWith(
                color: OrdoColors.torgText,
              ),
            ),
            Text(
              l10n.torgSubtitle,
              style: OrdoTypography.bodySmall.copyWith(
                color: OrdoColors.torgDim,
              ),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            Container(
              padding: const EdgeInsets.all(OrdoSpacing.lg),
              decoration: BoxDecoration(
                color: OrdoColors.torgSurface,
                borderRadius: OrdoRadii.xlAll,
                border: Border.all(color: OrdoColors.torgBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    draft.isEmpty ? l10n.torgListening : l10n.torgUnderstood,
                    style: OrdoTypography.caption.copyWith(
                      color: OrdoColors.torgSignal,
                      letterSpacing: 1.2,
                    ),
                  ),
                  TextField(
                    controller: _text,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 500,
                    style: OrdoTypography.title.copyWith(
                      color: OrdoColors.torgText,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.torgHint,
                      hintStyle: OrdoTypography.body.copyWith(
                        color: OrdoColors.torgDim,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      counterText: '',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  if (!draft.isEmpty) ...[
                    const SizedBox(height: OrdoSpacing.sm),
                    Wrap(
                      spacing: OrdoSpacing.xs,
                      runSpacing: OrdoSpacing.xs,
                      children: [
                        if (draft.model case final m?)
                          _Fact(label: l10n.torgModel, value: m),
                        if (draft.budget case final b?)
                          _Fact(
                            label: l10n.torgBudget,
                            value: l10n.torgUpTo(b.format()),
                          ),
                        if (draft.when case final w?)
                          _Fact(label: l10n.torgWhen, value: w),
                        if (draft.tradeIn case final t?)
                          _Fact(label: 'Trade-in', value: t),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton(
              label: l10n.torgStart,
              onPressed: _busy || draft.model == null ? null : _start,
            ),
            if (requests.isNotEmpty) ...[
              const SizedBox(height: OrdoSpacing.lg),
              Text(
                l10n.torgMyRequests,
                style: OrdoTypography.head.copyWith(color: OrdoColors.torgText),
              ),
              const SizedBox(height: OrdoSpacing.sm),
              for (final r in requests)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    r.kind == TorgKind.tradeIn
                        ? Icons.swap_horiz
                        : Icons.local_offer_outlined,
                    color: OrdoColors.torgSignal,
                  ),
                  title: Text(
                    r.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.label.copyWith(
                      color: OrdoColors.torgText,
                    ),
                  ),
                  subtitle: Text(
                    l10n.torgOffersCount(r.offers),
                    style: OrdoTypography.footnote.copyWith(
                      color: OrdoColors.torgDim,
                    ),
                  ),
                  trailing: r.bestPrice == null
                      ? null
                      : Text(
                          r.bestPrice!.format(),
                          style: OrdoTypography.torgMono.copyWith(
                            fontSize: 18,
                            color: OrdoColors.torgSignal,
                          ),
                        ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TorgLiveScreen(
                        requestId: r.id,
                        title: r.text,
                        kind: r.kind,
                        tradeInValue: null,
                        live: false,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.sm,
      vertical: OrdoSpacing.xxs,
    ),
    decoration: const BoxDecoration(
      color: OrdoColors.torgSurfaceRaised,
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label ',
            style: OrdoTypography.caption.copyWith(color: OrdoColors.torgDim),
          ),
          TextSpan(
            text: value,
            style: OrdoTypography.caption.copyWith(color: OrdoColors.torgText),
          ),
        ],
      ),
    ),
  );
}

/// Живой торг: предложения магазинов приходят в течение минуты.
class TorgLiveScreen extends ConsumerStatefulWidget {
  const new({
    required this.requestId,
    required this.title,
    required this.kind,
    required this.tradeInValue,
    this.live = true,
    super.key,
  });

  final String requestId;
  final String title;
  final TorgKind kind;

  /// Оценка своего телефона, если покупатель сдаёт его в зачёт.
  final Money? tradeInValue;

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
      setState(() => _left = (_left - 1).clamp(0, _duration));
      // Новые предложения проверяем каждые 3 секунды, пока идёт торг.
      if (_left > 0 && _left % 3 == 0) unawaited(_load());
      if (_left == 0) t.cancel();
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
    setState(() {
      switch (result) {
        case Ok(:final value):
          _offers = value;
          _error = null;
        case Err(:final failure):
          _error = failure;
      }
    });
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).tradeInLocked(offer.shopName),
              ),
            ),
          );
          ref.invalidate(myRequestsProvider);
          Navigator.of(context).pop();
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
    final chosen = _offers.elementAtOrNull(_selected ?? 0);
    final tradeIn = widget.kind == TorgKind.tradeIn;
    return Scaffold(
      backgroundColor: OrdoColors.torgBackground,
      appBar: AppBar(
        backgroundColor: OrdoColors.torgBackground,
        foregroundColor: OrdoColors.torgText,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              done ? l10n.torgDone : l10n.torgRunning,
              style: OrdoTypography.caption.copyWith(
                color: OrdoColors.torgSignal,
              ),
            ),
            Text(
              widget.title,
              style: OrdoTypography.title.copyWith(color: OrdoColors.torgText),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          Center(
            child: SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: _left / _duration,
                      strokeWidth: 6,
                      color: OrdoColors.torgSignal,
                      backgroundColor: OrdoColors.torgSurface.withValues(
                        alpha: 0.1,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_offers.length}',
                        style: OrdoTypography.torgMono.copyWith(
                          color: OrdoColors.torgText,
                        ),
                      ),
                      Text(
                        l10n.torgOffersShort,
                        style: OrdoTypography.caption.copyWith(
                          color: OrdoColors.torgDim,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          if (_error case final error?)
            Text(
              marketFailureText(l10n, error),
              style: OrdoTypography.body.copyWith(color: OrdoColors.torgDanger),
            ),
          if (_offers.isEmpty && _error == null)
            Text(
              done ? l10n.torgNoOffers : l10n.torgWaiting,
              textAlign: TextAlign.center,
              style: OrdoTypography.body.copyWith(color: OrdoColors.torgDim),
            ),
          for (final (i, offer) in _offers.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
              child: Pressable(
                onPressed: () => setState(() => _selected = i),
                child: Container(
                  padding: const EdgeInsets.all(OrdoSpacing.md),
                  decoration: BoxDecoration(
                    color: OrdoColors.torgSurface,
                    borderRadius: OrdoRadii.lgAll,
                    border: Border.all(
                      color: i == (_selected ?? 0)
                          ? OrdoColors.torgSignal
                          : OrdoColors.torgBorder,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      ShopAvatar(
                        name: offer.shopName,
                        highlight: offer == best,
                      ),
                      const SizedBox(width: OrdoSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              [offer.shopName, ?offer.locationName].join(' · '),
                              style: OrdoTypography.label.copyWith(
                                color: OrdoColors.torgText,
                              ),
                            ),
                            Text(
                              [
                                ?offer.item,
                                ?offer.perk,
                                if (offer.byAgent) l10n.torgByAgent,
                              ].join(' · '),
                              style: OrdoTypography.caption.copyWith(
                                color: OrdoColors.torgDim,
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
                            style: OrdoTypography.torgMono.copyWith(
                              fontSize: 20,
                              color: offer == best
                                  ? OrdoColors.torgSignal
                                  : OrdoColors.torgText,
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
                        padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                        child: Text(
                          l10n.torgToPay((chosen.price - t).format()),
                          textAlign: TextAlign.center,
                          style: OrdoTypography.body.copyWith(
                            color: OrdoColors.torgText,
                          ),
                        ),
                      ),
                    OrdoButton(
                      label: tradeIn
                          ? l10n.tradeInLock
                          : l10n.torgTake(chosen.price.format()),
                      onPressed: _busy || chosen.status == 'accepted'
                          ? null
                          : () => _accept(chosen),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Trade-in онлайн: магазины оценивают телефон покупателя.
class TradeInOnlineScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TradeInOnlineScreen> createState() =>
      _TradeInOnlineScreenState();
}

enum _Condition { excellent, good, worn }

class _TradeInOnlineScreenState extends ConsumerState<TradeInOnlineScreen> {
  final _model = TextEditingController();
  _Condition _condition = _Condition.good;
  double _battery = 85;
  bool _busy = false;

  @override
  void dispose() {
    _model.dispose();
    super.dispose();
  }

  String _conditionText(AppLocalizations l10n, _Condition c) => switch (c) {
    _Condition.excellent => l10n.tradeInExcellent,
    _Condition.good => l10n.tradeInGood,
    _Condition.worn => l10n.tradeInWorn,
  };

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final model = _model.text.trim();
    final text = [
      model,
      _conditionText(l10n, _condition),
      l10n.cashierBattery(_battery.round()),
    ].join(' · ');
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .createRequest(
          TorgDraft(text: text, kind: TorgKind.tradeIn, model: model),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok(:final value):
        ref.invalidate(myRequestsProvider);
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TorgLiveScreen(
              requestId: value,
              title: text,
              kind: TorgKind.tradeIn,
              tradeInValue: null,
            ),
          ),
        );
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            // Экран открывается с главной маркета, а не вкладкой: нужен
            // явный путь назад.
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.chevron_left),
                label: Text(l10n.marketBack),
              ),
            ),
            Text(l10n.tradeInOnlineTitle, style: OrdoTypography.largeTitle),
            Text(
              l10n.tradeInOnlineSubtitle,
              style: OrdoTypography.bodySmall.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            OrdoTextField(
              label: l10n.tradeInPickModel,
              hint: 'iPhone 12 64 ГБ',
              controller: _model,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: OrdoSpacing.md),
            Text(l10n.tradeInCondition, style: OrdoTypography.subtitle),
            const SizedBox(height: OrdoSpacing.xs),
            Wrap(
              spacing: OrdoSpacing.xs,
              children: [
                for (final c in _Condition.values)
                  OrdoChip(
                    label: _conditionText(l10n, c),
                    selected: _condition == c,
                    onSelected: (_) => setState(() => _condition = c),
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.tradeInBatteryLabel,
                    style: OrdoTypography.subtitle,
                  ),
                ),
                Text('${_battery.round()}%', style: OrdoTypography.amountSmall),
              ],
            ),
            Slider(
              value: _battery,
              min: 50,
              max: 100,
              divisions: 50,
              activeColor: OrdoColors.graphite,
              onChanged: (v) => setState(() => _battery = v),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton(
              label: l10n.tradeInAskShops,
              onPressed: _busy || _model.text.trim().isEmpty ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
