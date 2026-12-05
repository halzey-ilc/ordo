import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_browse.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/passport_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

String orderStatusText(AppLocalizations l10n, OrderStatus status) =>
    switch (status) {
      OrderStatus.newOrder => l10n.orderStatusNew,
      OrderStatus.ready => l10n.orderStatusReady,
      OrderStatus.completed => l10n.orderStatusCompleted,
      OrderStatus.cancelled => l10n.orderStatusCancelled,
    };

/// Бронь оформлена: код для продавца, где забрать, оплата при получении.
class OrderScreen extends ConsumerWidget {
  const new({required this.order, super.key});

  final MarketOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        title: Text(l10n.orderTitle, style: OrdoTypography.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          OrdoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(order.title, style: OrdoTypography.label),
                Text(
                  [order.shopName, ?order.locationAddress].join(' · '),
                  style: OrdoTypography.caption.copyWith(
                    color: OrdoColors.muted,
                  ),
                ),
                const SizedBox(height: OrdoSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: Tag(
                        orderStatusText(l10n, order.status),
                        color: order.status == OrderStatus.ready
                            ? OrdoColors.success
                            : OrdoColors.info,
                      ),
                    ),
                    Text(order.total.format(), style: OrdoTypography.title),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: OrdoSpacing.lg),
          if (order.status.isOpen) ...[
            Text(
              l10n.orderShowSeller,
              textAlign: TextAlign.center,
              style: OrdoTypography.subtitle,
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrderCode(code: order.code),
            const SizedBox(height: OrdoSpacing.md),
            Text(
              l10n.orderPayHint,
              textAlign: TextAlign.center,
              style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
            ),
          ],
          if (order.warrantyUntil case final until?) ...[
            const SizedBox(height: OrdoSpacing.md),
            OrdoCard(
              child: Text(
                l10n.orderWarrantyUntil(
                  MaterialLocalizations.of(context).formatMediumDate(until),
                ),
                style: OrdoTypography.label,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: order.status.isOpen
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OrdoSpacing.screen),
                child: OrdoButton.secondary(
                  label: l10n.orderCancel,
                  onPressed: () async {
                    final result = await ref
                        .read(marketRepositoryProvider)
                        .setOrderStatus(order.id, OrderStatus.cancelled);
                    if (!context.mounted) return;
                    switch (result) {
                      case Ok():
                        ref.invalidate(myOrdersProvider);
                        Navigator.of(context).pop();
                      case Err(:final failure):
                        showMarketError(context, failure);
                    }
                  },
                ),
              ),
            )
          : null,
    );
  }
}

/// Мои покупки: брони, выданные товары с гарантией, паспорт вещи.
class PurchasesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(myOrdersProvider);
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      appBar: AppBar(
        backgroundColor: OrdoColors.background,
        titleSpacing: OrdoSpacing.screen,
        title: Text(l10n.purchasesTitle, style: OrdoTypography.title),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myOrdersProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            OrdoCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const PassportScreen()),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_outlined),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.passportTitle, style: OrdoTypography.label),
                        Text(
                          l10n.passportHint,
                          style: OrdoTypography.caption.copyWith(
                            color: OrdoColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            ...switch (result) {
              AsyncData(:final value) when value.isEmpty => [
                Padding(
                  padding: const EdgeInsets.all(OrdoSpacing.xl),
                  child: Text(
                    l10n.purchasesEmpty,
                    textAlign: TextAlign.center,
                    style: OrdoTypography.body.copyWith(
                      color: OrdoColors.muted,
                    ),
                  ),
                ),
              ],
              AsyncData(:final value) => [
                for (final order in value)
                  Padding(
                    padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                    child: OrdoCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OrderScreen(order: order),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  order.shopName,
                                  style: OrdoTypography.caption.copyWith(
                                    color: OrdoColors.muted,
                                  ),
                                ),
                              ),
                              Tag(
                                orderStatusText(l10n, order.status),
                                color: switch (order.status) {
                                  OrderStatus.ready => OrdoColors.success,
                                  OrderStatus.cancelled => OrdoColors.muted,
                                  _ => OrdoColors.info,
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: OrdoSpacing.xs),
                          Text(order.title, style: OrdoTypography.label),
                          if (order.warrantyUntil case final until?)
                            Text(
                              l10n.orderWarrantyUntil(
                                dates.formatMediumDate(until),
                              ),
                              style: OrdoTypography.caption,
                            ),
                          if (order.imei case final imei?)
                            Text(
                              'IMEI $imei',
                              style: OrdoTypography.caption.copyWith(
                                color: OrdoColors.muted,
                              ),
                            ),
                          if (order.status.isOpen)
                            Text(
                              l10n.orderCodeLine(order.code),
                              style: OrdoTypography.label,
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
              AsyncError(:final error) => [
                MarketErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(myOrdersProvider),
                ),
              ],
              _ => [const Center(child: CircularProgressIndicator())],
            },
          ],
        ),
      ),
    );
  }
}
