import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_cards.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String orderStatusText(AppLocalizations l10n, OrderStatus status) =>
    switch (status) {
      OrderStatus.newOrder => l10n.orderStatusNew,
      OrderStatus.ready => l10n.orderStatusReady,
      OrderStatus.completed => l10n.orderStatusCompleted,
      OrderStatus.cancelled => l10n.orderStatusCancelled,
    };

OrdoBadgeTone orderStatusTone(OrderStatus status) => switch (status) {
  OrderStatus.ready => OrdoBadgeTone.success,
  OrderStatus.newOrder => OrdoBadgeTone.primary,
  OrderStatus.completed => OrdoBadgeTone.primary,
  OrderStatus.cancelled => OrdoBadgeTone.offline,
};

/// Бронь: код и QR для продавца, где забрать, оплата при получении.
class OrderScreen extends ConsumerStatefulWidget {
  const new({required this.order, super.key});

  final MarketOrder order;

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  var _busy = false;

  Future<void> _cancel() async {
    setState(() => _busy = true);
    final result = await ref
        .read(marketRepositoryProvider)
        .setOrderStatus(widget.order.id, OrderStatus.cancelled);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case Ok():
        ref.invalidate(myOrdersProvider);
        Navigator.of(context).pop();
      case Err(:final failure):
        showMarketError(context, failure);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = widget.order;
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(OrdoIcons.chevronLeft),
                label: Text(l10n.marketBack),
              ),
            ),
            const SizedBox(height: OrdoSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.orderTitle,
                    style: OrdoTypography.largeTitle,
                  ),
                ),
                OrdoBadge(
                  orderStatusText(l10n, order.status),
                  tone: orderStatusTone(order.status),
                ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.xs),
            Text(
              [order.title, order.total.format()].join(' · '),
              style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.lg),
            if (order.status.isOpen) ...[
              Text(
                l10n.orderShowSeller,
                textAlign: TextAlign.center,
                style: OrdoTypography.head,
              ),
              const SizedBox(height: OrdoSpacing.md),
              OrderCode(code: order.code),
              const SizedBox(height: OrdoSpacing.lg),
            ],
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                OrdoRow(
                  leading: ShopAvatar(name: order.shopName),
                  title: order.shopName,
                  subtitle: order.locationAddress ?? order.locationName,
                  trailing: switch (order.orgId) {
                    final org? => OrdoButton.small(
                      label: l10n.marketWrite,
                      onPressed: () => openShopChat(
                        context,
                        ref,
                        orgId: org,
                        shopName: order.shopName,
                        orderId: order.id,
                      ),
                    ),
                    null => null,
                  },
                ),
                if (order.status.isOpen)
                  OrdoRow(
                    leading: const OrdoIconTile(OrdoIcons.paymentsOutlined),
                    title: l10n.orderPayTitle,
                    subtitle: l10n.orderPayHint,
                  ),
                if (order.warrantyUntil case final until?)
                  OrdoRow(
                    leading: const OrdoIconTile(
                      OrdoIcons.verifiedOutlined,
                      color: OrdoColors.success,
                    ),
                    title: l10n.orderWarrantyUntil(
                      DateFormat('d MMMM yyyy', 'ru').format(until),
                    ),
                    subtitle: order.imei,
                  ),
              ],
            ),
            const SizedBox(height: OrdoSpacing.lg),
          ],
        ),
      ),
      bottomNavigationBar: order.status.isOpen
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OrdoSpacing.screen,
                  OrdoSpacing.sm,
                  OrdoSpacing.screen,
                  OrdoSpacing.lg,
                ),
                child: OrdoButton.secondary(
                  label: l10n.orderCancel,
                  onPressed: _busy ? null : _cancel,
                ),
              ),
            )
          : null,
    );
  }
}
