import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Бронь покупателя над перепиской: что, за сколько и «Собрали». Брони живут
/// на сервере: без сети или без открытой брони полосы просто нет.
class ShopOrderBanner extends ConsumerWidget {
  const new({required this.orgId, required this.orderId, super.key});

  final String? orgId;
  final String? orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final org = orgId;
    final id = orderId;
    if (org == null || id == null) return const SizedBox.shrink();
    final order = ref
        .watch(shopOrdersProvider(org))
        .value
        ?.where((o) => o.id == id && o.status.isOpen)
        .firstOrNull;
    if (order == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Container(
      color: OrdoColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: OrdoSpacing.lg,
        vertical: OrdoSpacing.sm,
      ),
      child: Row(
        children: [
          Container(width: 3, height: 40, color: OrdoColors.primary),
          const SizedBox(width: OrdoSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chatOrderBanner(order.code),
                  style: OrdoTypography.label.copyWith(
                    color: OrdoColors.primary,
                  ),
                ),
                Text(
                  '${order.title} · ${order.total.format()}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: OrdoTypography.footnote,
                ),
              ],
            ),
          ),
          const SizedBox(width: OrdoSpacing.sm),
          if (order.status == OrderStatus.newOrder)
            OrdoButton.small(
              label: l10n.chatOrderCollected,
              variant: OrdoButtonVariant.primary,
              onPressed: () async {
                final result = await ref
                    .read(marketRepositoryProvider)
                    .setOrderStatus(id, OrderStatus.ready);
                if (!context.mounted) return;
                switch (result) {
                  case Ok():
                    ref.invalidate(shopOrdersProvider(org));
                  case Err(:final failure):
                    showMarketError(context, failure);
                }
              },
            )
          else
            OrdoBadge(l10n.chatOrderReady, tone: OrdoBadgeTone.success),
        ],
      ),
    );
  }
}
