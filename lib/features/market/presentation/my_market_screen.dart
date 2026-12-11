import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_cards.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/features/market/presentation/passport_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Мои» (F-16): открытые брони с кодом, гарантии, история покупок и
/// проверка телефона по IMEI.
class MyMarketScreen extends ConsumerWidget {
  const new({this.onExit, super.key});

  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(myOrdersProvider);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myOrdersProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.screen,
              OrdoSpacing.sm,
              OrdoSpacing.screen,
              OrdoSpacing.tabBarClearance,
            ),
            children: [
              MarketHeader(title: l10n.marketMine, onExit: onExit),
              ...switch (result) {
                AsyncData(:final value) => _content(context, value),
                AsyncError(:final error) => [
                  MarketErrorView(
                    error: error,
                    onRetry: () => ref.invalidate(myOrdersProvider),
                  ),
                ],
                _ => [
                  const Padding(
                    padding: EdgeInsets.all(OrdoSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              },
              OrdoSectionHeader(l10n.marketMore),
              OrdoGroup(
                margin: EdgeInsets.zero,
                children: [
                  OrdoRow(
                    leading: const OrdoIconTile(Icons.chat_bubble_outline),
                    title: l10n.chatTitle,
                    subtitle: l10n.marketChatsHint,
                    trailing: switch (ref.watch(chatUnreadProvider)) {
                      0 => null,
                      final n => OrdoCounter(n, accent: true),
                    },
                    chevron: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatsScreen(
                          backLabel: l10n.marketMine,
                          canCreate: false,
                        ),
                      ),
                    ),
                  ),
                  OrdoRow(
                    leading: const OrdoIconTile(Icons.fact_check_outlined),
                    title: l10n.passportTitle,
                    subtitle: l10n.passportHint,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const PassportScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, List<MarketOrder> orders) {
    final l10n = AppLocalizations.of(context);
    final day = DateFormat('d MMMM', 'ru');
    final full = DateFormat('d MMMM yyyy', 'ru');
    final open = [
      for (final o in orders)
        if (o.status.isOpen) o,
    ];
    final warranties = [
      for (final o in orders)
        if (o.warrantyUntil case final until?
            when until.isAfter(DateTime.now()))
          (o, until),
    ];
    final history = [
      for (final o in orders)
        if (!o.status.isOpen) o,
    ];
    void show(MarketOrder order) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => OrderScreen(order: order)));

    if (orders.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: OrdoSpacing.xl),
          child: OrdoEmptyState(
            icon: Icons.shopping_bag_outlined,
            title: l10n.purchasesEmpty,
            message: l10n.marketMineEmptyHint,
          ),
        ),
      ];
    }
    return [
      for (final order in open) ...[
        const SizedBox(height: OrdoSpacing.lg),
        ActiveOrderCard(order: order),
      ],
      if (warranties.isNotEmpty) ...[
        OrdoSectionHeader(l10n.marketWarranties),
        OrdoGroup(
          margin: EdgeInsets.zero,
          children: [
            for (final (order, until) in warranties)
              OrdoRow(
                leading: const OrdoIconTile(
                  Icons.verified_outlined,
                  color: OrdoColors.success,
                ),
                title: order.imei == null
                    ? order.title
                    : l10n.marketWarrantyItem(
                        order.productName,
                        order.imei!.substring(order.imei!.length - 4),
                      ),
                subtitle: l10n.marketWarrantyTill(
                  full.format(until),
                  order.shopName,
                ),
                onTap: () => show(order),
              ),
          ],
        ),
      ],
      if (history.isNotEmpty) ...[
        OrdoSectionHeader(l10n.marketHistory),
        OrdoGroup(
          margin: EdgeInsets.zero,
          children: [
            for (final order in history)
              OrdoRow(
                leading: ShopAvatar(name: order.shopName),
                title: [order.shopName, order.total.format()].join(' · '),
                subtitle: [
                  day.format(order.completedAt ?? order.createdAt),
                  order.title,
                ].join(' · '),
                trailing: order.status == OrderStatus.cancelled
                    ? OrdoBadge(
                        orderStatusText(l10n, order.status),
                        tone: OrdoBadgeTone.offline,
                      )
                    : null,
                onTap: () => show(order),
              ),
          ],
        ),
      ],
    ];
  }
}
