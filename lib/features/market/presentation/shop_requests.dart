import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Запрос Торга в магазине (F-10): что просят, что ответил агент, и две
/// кнопки — отдать по цене агента или дать свою.
class ShopRequestCard extends ConsumerWidget {
  const new({
    required this.request,
    required this.orgId,
    required this.locationId,
    super.key,
  });

  final ShopRequest request;
  final String orgId;
  final String locationId;

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(marketRepositoryProvider)
        .approveOffer(requestId: request.id, orgId: orgId);
    if (!context.mounted) return;
    _done(context, ref, result);
  }

  Future<void> _ownPrice(BuildContext context, WidgetRef ref) async {
    StockVariant? variant;
    if (request.kind == TorgKind.buy) {
      variant = await showVariantPicker(context);
      if (variant == null || !context.mounted) return;
    }
    final offer = await showDialog<(int, String)>(
      context: context,
      builder: (_) => _OwnPriceDialog(request: request, variant: variant),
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
    _done(context, ref, result);
  }

  void _done(
    BuildContext context,
    WidgetRef ref,
    Result<void, MarketFailure> result,
  ) {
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
    final r = request;
    final what = r.model ?? r.text;
    final muted = OrdoTypography.caption.copyWith(color: OrdoColors.muted);
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(switch (r.target) {
                  final t? => l10n.shopMarketCeiling(what, t.format()),
                  null => what,
                }, style: OrdoTypography.label),
              ),
              if (r.won)
                OrdoBadge(l10n.shopMarketWonBadge, tone: OrdoBadgeTone.success),
            ],
          ),
          const SizedBox(height: OrdoSpacing.xxs),
          if (r.won && r.myPrice != null)
            Text(
              [
                l10n.shopMarketSoldFor(r.myPrice!.format()),
                ?r.myPerk,
              ].join(' + '),
              style: muted,
            )
          else if (r.awaitingApproval && r.myPrice != null)
            _AgentLine(request: r)
          else if (r.myPrice != null)
            Text(
              [
                l10n.shopMarketOurPrice(r.myPrice!.format()),
                if (r.bestPrice case final b? when !r.leading)
                  l10n.shopMarketBest(b.format()),
              ].join(' · '),
              style: muted.copyWith(
                color: r.leading ? OrdoColors.success : OrdoColors.muted,
              ),
            ),
          if (r.open && !r.won) ...[
            const SizedBox(height: OrdoSpacing.md),
            Row(
              children: [
                if (r.awaitingApproval && r.myPrice != null) ...[
                  Expanded(
                    child: OrdoButton(
                      label: l10n.shopMarketGive(r.myPrice!.format()),
                      size: OrdoButtonSize.small,
                      onPressed: () => _approve(context, ref),
                    ),
                  ),
                  const SizedBox(width: OrdoSpacing.sm),
                ],
                if (r.awaitingApproval && r.myPrice != null)
                  OrdoButton.small(
                    label: l10n.shopMarketOwnPrice,
                    onPressed: () => _ownPrice(context, ref),
                  )
                else
                  Expanded(
                    child: OrdoButton(
                      label: l10n.shopMarketOwnPrice,
                      variant: OrdoButtonVariant.tonal,
                      size: OrdoButtonSize.small,
                      onPressed: () => _ownPrice(context, ref),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// «агент предлагает 93 400 · осталось 0:38»: таймер идёт, пока покупатель
/// ждёт ответа в живом раунде.
class _AgentLine extends StatefulWidget {
  const new({required this.request});

  final ShopRequest request;

  @override
  State<_AgentLine> createState() => _AgentLineState();
}

class _AgentLineState extends State<_AgentLine> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.request.leftIn(DateTime.now()) > Duration.zero) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (widget.request.leftIn(DateTime.now()) == Duration.zero) {
          _timer?.cancel();
        }
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = widget.request.leftIn(DateTime.now());
    final seconds = left.inSeconds % 60;
    return Text(
      [
        l10n.shopMarketAgentOffers(widget.request.myPrice!.format()),
        if (left > Duration.zero)
          l10n.shopMarketTimeLeft(
            '${left.inMinutes}:${seconds.toString().padLeft(2, '0')}',
          ),
      ].join(' · '),
      style: OrdoTypography.caption.copyWith(color: OrdoColors.warning),
    );
  }
}

class _OwnPriceDialog extends StatefulWidget {
  const new({required this.request, required this.variant});

  final ShopRequest request;
  final StockVariant? variant;

  @override
  State<_OwnPriceDialog> createState() => _OwnPriceDialogState();
}

class _OwnPriceDialogState extends State<_OwnPriceDialog> {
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
