import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Плавающая панель вкладок: Сегодня, Склад, Деньги, Чаты — и шафрановая
/// кнопка продажи в центре. Каждая вкладка хранит свой стек экранов,
/// касса открывается поверх, без вкладок.
class AppShell extends ConsumerWidget {
  const new({required this.shell, required this.onNewSale, super.key});

  final StatefulNavigationShell shell;
  final VoidCallback onNewSale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Пока приложение открыто, коллеги видят продавца «в сети».
    ref
      ..watch(presenceBeatProvider)
      ..watch(incognitoSweepProvider);
    return PopScope(
      // «Назад» с любой вкладки ведёт на «Сегодня» и только оттуда
      // закрывает приложение.
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) shell.goBranch(0);
      },
      child: OrdoBarReveal(
        child: shell,
        builder: (context, collapsed, body) => Scaffold(
          backgroundColor: OrdoColors.background,
          // Списки уходят под плавающую панель, а не обрезаются над ней.
          extendBody: true,
          body: body,
          bottomNavigationBar: OrdoTabBar(
            collapsed: collapsed,
            selected: shell.currentIndex,
            onSelected: (index) => shell.goBranch(
              index,
              initialLocation: index == shell.currentIndex,
            ),
            tabs: [
              OrdoTab(
                icon: OrdoIcons.homeOutlined,
                selectedIcon: OrdoIcons.home,
                label: l10n.navToday,
              ),
              OrdoTab(
                icon: OrdoIcons.inventory2Outlined,
                selectedIcon: OrdoIcons.inventory2,
                label: l10n.navStock,
              ),
              OrdoTab(
                icon: OrdoIcons.accountBalanceWalletOutlined,
                selectedIcon: OrdoIcons.accountBalanceWallet,
                label: l10n.navMoney,
              ),
              OrdoTab(
                icon: OrdoIcons.chatBubbleOutline,
                selectedIcon: OrdoIcons.chatBubble,
                label: l10n.navChats,
                badge: ref.watch(chatUnreadProvider),
              ),
            ],
            action: OrdoFab(
              icon: OrdoIcons.qrCodeScanner,
              semanticLabel: l10n.navNewSale,
              onPressed: onNewSale,
            ),
          ),
        ),
      ),
    );
  }
}
