import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/presentation/market_browse.dart';
import 'package:ordo/features/market/presentation/order_screen.dart';
import 'package:ordo/features/market/presentation/torg_screens.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ordo Market для покупателя: Главная, Торг, Trade-in, Покупки.
class MarketScreen extends StatefulWidget {
  const new({this.onExit, this.initialTab = 0, super.key});

  /// Вкладка при открытии: 1 — Ordo Торг.
  final int initialTab;

  /// Выйти из маркета: продавцу — в свой магазин, покупателю без магазина —
  /// к регистрации магазина.
  final VoidCallback? onExit;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final torg = _tab == 1;
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          MarketHome(
            onTorg: () => setState(() => _tab = 1),
            onExit: widget.onExit,
          ),
          const TorgScreen(),
          const TradeInOnlineScreen(),
          const PurchasesScreen(),
        ],
      ),
      // На вкладке Торга панель тоже тёмная, как и сам экран.
      bottomNavigationBar: NavigationBar(
        backgroundColor: torg ? OrdoColors.torgSurface : OrdoColors.surface,
        indicatorColor: torg ? OrdoColors.torgSignal : OrdoColors.accent,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        labelTextStyle: WidgetStatePropertyAll(
          OrdoTypography.footnote.copyWith(
            color: torg ? OrdoColors.torgDim : OrdoColors.muted,
          ),
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.storefront_outlined),
            selectedIcon: const Icon(Icons.storefront),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.local_offer_outlined),
            selectedIcon: const Icon(Icons.local_offer),
            label: l10n.marketTorg,
          ),
          NavigationDestination(
            icon: const Icon(Icons.swap_horiz),
            label: l10n.homeTradeIn,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_bag_outlined),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: l10n.marketPurchases,
          ),
        ],
      ),
    );
  }
}
