import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/market/presentation/market_home.dart';
import 'package:ordo/features/market/presentation/my_market_screen.dart';
import 'package:ordo/features/market/presentation/torg_screens.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Разделы маркета. Первые четыре — вкладки, Торг — кнопка в центре.
enum MarketTab { home, catalog, orders, chats, torg }

/// Ordo Market для покупателя. Trade-in открывается с главной: это не
/// отдельное место, а одно действие.
class MarketScreen extends ConsumerStatefulWidget {
  const new({
    this.onExit,
    this.account,
    this.initialTab = MarketTab.home,
    super.key,
  });

  /// Аватар вошедшего с переключателем «Магазин | Маркет».
  final Widget? account;

  final MarketTab initialTab;

  /// Выйти из маркета: продавцу — в свой магазин, покупателю без магазина —
  /// к регистрации магазина.
  final VoidCallback? onExit;

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  late MarketTab _tab = widget.initialTab;

  bool get _guest => ref.watch(currentUserIdProvider) == null;

  /// Вкладка строится при первом открытии: маркет не ждёт чатов и броней.
  late final Set<MarketTab> _opened = {widget.initialTab};

  void _open(MarketTab tab) => setState(() {
    _tab = tab;
    _opened.add(tab);
  });

  Widget _body(MarketTab tab) => switch (tab) {
    MarketTab.home => MarketHome(
      onExit: widget.onExit,
      account: widget.account,
      onTorg: () => _open(MarketTab.torg),
      onCatalog: () => _open(MarketTab.catalog),
    ),
    MarketTab.catalog => MarketHome(
      catalog: true,
      onExit: widget.onExit,
      account: widget.account,
    ),
    MarketTab.orders => MyMarketScreen(onExit: widget.onExit),
    MarketTab.chats when _guest => const _GuestChats(),
    MarketTab.chats => const ChatsScreen(isTab: true, buyer: true),
    MarketTab.torg => const TorgScreen(),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final torg = _tab == MarketTab.torg;
    return OrdoBarReveal(
      child: IndexedStack(
        index: _tab.index,
        children: [
          for (final tab in MarketTab.values)
            if (_opened.contains(tab))
              // Скрытые вкладки не крутят ленту и радар: бережём батарею.
              TickerMode(enabled: tab == _tab, child: _body(tab))
            else
              const SizedBox.shrink(),
        ],
      ),
      builder: (context, collapsed, body) => Scaffold(
        backgroundColor: torg
            ? OrdoColors.torgBackground
            : OrdoColors.background,
        extendBody: true,
        body: body,
        bottomNavigationBar: OrdoTabBar(
          collapsed: collapsed,
          dark: torg,
          selected: _tab.index,
          onSelected: (i) => _open(MarketTab.values[i]),
          tabs: [
            OrdoTab(
              icon: OrdoIcons.homeOutlined,
              selectedIcon: OrdoIcons.home,
              label: l10n.marketTabHome,
            ),
            OrdoTab(
              icon: OrdoIcons.gridViewOutlined,
              selectedIcon: OrdoIcons.gridViewRounded,
              label: l10n.marketTabCatalog,
            ),
            OrdoTab(
              icon: OrdoIcons.shoppingBagOutlined,
              selectedIcon: OrdoIcons.shoppingBag,
              label: l10n.marketTabOrders,
            ),
            OrdoTab(
              icon: OrdoIcons.chatBubbleOutline,
              selectedIcon: OrdoIcons.chatBubble,
              label: l10n.navChats,
              badge: ref.watch(chatUnreadProvider),
            ),
          ],
          action: OrdoFab(
            icon: OrdoIcons.showChart,
            semanticLabel: l10n.marketTorg,
            torg: true,
            onPressed: () => _open(MarketTab.torg),
          ),
        ),
      ),
    );
  }
}

/// Чаты гостя: переписки ещё нет, но понятно, с кем она будет.
class _GuestChats extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: OrdoColors.background,
      child: SafeArea(
        child: Center(
          child: GuestInvite(
            reason: AccountReason.chat,
            icon: OrdoIcons.chatBubbleOutline,
            title: l10n.guestChatsTitle,
            message: l10n.guestChatsHint,
          ),
        ),
      ),
    );
  }
}
