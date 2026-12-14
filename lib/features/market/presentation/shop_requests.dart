import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Запрос Торга в магазине (F-10): что просят, что ответил агент, и две
/// кнопки — отдать по цене агента или дать свою.
class ShopRequestCard extends ConsumerWidget {
  const new({
    required this.request,
    required this.orgId,
    required this.onHaggle,
    super.key,
  });

  final ShopRequest request;
  final String orgId;

  /// Сесть за стол торга.
  final VoidCallback onHaggle;

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(marketRepositoryProvider)
        .approveOffer(requestId: request.id, orgId: orgId);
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
                if (r.buyerPrice case final ask? when r.countered)
                  l10n.haggleCardAsks(ask.format()),
                l10n.shopMarketOurPrice(r.myPrice!.format()),
                if (r.bestPrice case final b? when !r.leading)
                  l10n.shopMarketBest(b.format()),
              ].join(' · '),
              style: muted.copyWith(
                color: r.countered
                    ? OrdoColors.warning
                    : r.leading
                    ? OrdoColors.success
                    : OrdoColors.muted,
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
                  OrdoButton.small(label: l10n.haggleOpen, onPressed: onHaggle)
                else
                  Expanded(
                    child: OrdoButton(
                      label: l10n.haggleOpen,
                      variant: OrdoButtonVariant.tonal,
                      size: OrdoButtonSize.small,
                      onPressed: onHaggle,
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
