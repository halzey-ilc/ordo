import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Брони покупателей магазина: собрать, выдать, отменить, написать.
class ShopOrdersScreen extends StatelessWidget {
  const new({required this.orgId, super.key});

  final String orgId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: OrdoColors.background,
    appBar: AppBar(
      backgroundColor: OrdoColors.background,
      title: Text(
        AppLocalizations.of(context).shopMarketOrdersRow,
        style: OrdoTypography.title,
      ),
    ),
    body: _OrdersList(orgId: orgId),
  );
}

class _OrdersList extends ConsumerWidget {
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
    return switch (ref.watch(shopOrdersProvider(orgId))) {
      AsyncData(value: final orders) => RefreshIndicator(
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
      AsyncError(:final error) => MarketErrorView(
        error: error,
        onRetry: () => ref.invalidate(shopOrdersProvider(orgId)),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}
