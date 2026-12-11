import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/presentation/market_home.dart';
import 'package:ordo/features/market/presentation/my_market_screen.dart';
import 'package:ordo/features/market/presentation/torg_screens.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ordo Market для покупателя: «Найти», «Торг», «Мои» на плавающей панели.
/// Trade-in открывается с главной: это не отдельное место, а одно действие.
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
      backgroundColor: torg ? OrdoColors.torgBackground : OrdoColors.background,
      extendBody: true,
      body: IndexedStack(
        index: _tab,
        children: [
          MarketHome(onExit: widget.onExit),
          const TorgScreen(),
          MyMarketScreen(onExit: widget.onExit),
        ],
      ),
      bottomNavigationBar: OrdoTabBar(
        dark: torg,
        selected: _tab,
        onSelected: (i) => setState(() => _tab = i),
        tabs: [
          OrdoTab(icon: Icons.search, label: l10n.marketFind),
          OrdoTab(
            icon: Icons.local_offer_outlined,
            selectedIcon: Icons.local_offer,
            label: l10n.marketTorg,
          ),
          OrdoTab(
            icon: Icons.shopping_bag_outlined,
            selectedIcon: Icons.shopping_bag,
            label: l10n.marketMine,
          ),
        ],
      ),
    );
  }
}
