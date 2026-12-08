import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Плавающая панель вкладок: Сегодня, Товары, Деньги, Люди — и шафрановая
/// кнопка новой продажи рядом. Каждая вкладка хранит свой стек экранов,
/// касса открывается поверх, без вкладок.
class AppShell extends StatelessWidget {
  const new({required this.shell, required this.onNewSale, super.key});

  final StatefulNavigationShell shell;
  final VoidCallback onNewSale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: OrdoColors.background,
      body: shell,
      bottomNavigationBar: ColoredBox(
        color: OrdoColors.background,
        child: Padding(
          padding: const EdgeInsets.only(top: OrdoSpacing.sm),
          child: OrdoTabBar(
            selected: shell.currentIndex,
            onSelected: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            tabs: [
              OrdoTab(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: l10n.navToday,
              ),
              OrdoTab(
                icon: Icons.inventory_2_outlined,
                selectedIcon: Icons.inventory_2,
                label: l10n.navGoods,
              ),
              OrdoTab(
                icon: Icons.account_balance_wallet_outlined,
                selectedIcon: Icons.account_balance_wallet,
                label: l10n.navMoney,
              ),
              OrdoTab(
                icon: Icons.people_outline,
                selectedIcon: Icons.people,
                label: l10n.navPeople,
              ),
            ],
            action: OrdoFab(
              icon: Icons.qr_code_scanner,
              semanticLabel: l10n.navNewSale,
              onPressed: onNewSale,
            ),
          ),
        ),
      ),
    );
  }
}
