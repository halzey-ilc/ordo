import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/app_shell.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/guest_sheet.dart';
import 'package:ordo/app/more_screen.dart';
import 'package:ordo/app/people_screen.dart';
import 'package:ordo/app/placeholder_screen.dart';
import 'package:ordo/app/shop_start_launcher.dart';
import 'package:ordo/app/space_sheet.dart';
import 'package:ordo/design_system/showcase/components_showcase_screen.dart';
import 'package:ordo/features/assistant/assistant.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/home/home_screen.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
import 'package:ordo/features/sales/sales.dart';
import 'package:ordo/features/spreadsheet/spreadsheet.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Пути экранов. Строки путей живут только здесь, чтобы переход не ломался
/// от опечатки в другом файле.
abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';

  /// Вход, после которого регистрируют магазин.
  static const signInShop = '/sign-in?shop=1';
  static const welcome = '/welcome';
  static const loading = '/loading';
  static const onboarding = '/onboarding';
  static const join = '/join';
  static const dashboard = '/home';
  static const cashier = '/cashier';
  static const catalog = '/catalog';
  static const debts = '/debts';
  static const more = '/more';
  static const people = '/people';
  static const chats = '/chats';
  static const assistant = '/assistant';
  static const photoReceipt = '/receipt-photo';
  static const analytics = '/analytics';
  static const torg = '/torg';
  static const reports = '/reports';
  static const receipt = '/receipt';
  static const market = '/market';
  static const shopMarket = '/shop-market';
  static String haggle(String id) => '/haggle/$id';
  static String unit(String id) => '/unit/$id';
  static const productNew = '/catalog/new';
  static String product(String id) => '/catalog/product/$id';
  static String productEdit(String id) => '/catalog/product/$id/edit';
  static const team = '/team';

  /// Витрина компонентов. Только в dev-сборке.
  static const devComponents = '/dev/components';
}

/// Всё, что доступно покупателю. Список разрешённого, а не запрещённого:
/// новый экран магазина по умолчанию для него закрыт.
const _buyerRoutes = <String>{
  AppRoutes.market,
  AppRoutes.torg,
  AppRoutes.more,
  // Решил открыть свой магазин или получил код приглашения.
  AppRoutes.onboarding,
  AppRoutes.join,
};

/// Экран, на котором должен быть пользователь в данном состоянии сессии.
/// `null` — внутри приложения можно ходить свободно.
///
/// [welcomeSeen] — приветствие уже показывали; `null` — ещё не прочитали.
/// [gateOpen] — вход открыт поверх Маркета: уводить с него нельзя.
String? routeForSession(
  SessionStatus? status,
  String location, {
  bool? welcomeSeen = true,
  bool gateOpen = false,
}) {
  if (gateOpen && location == AppRoutes.market) return null;
  if (status == SessionStatus.signedOut) {
    return _routeForGuest(location, welcomeSeen: welcomeSeen);
  }
  if (status == SessionStatus.buyer) {
    return _buyerRoutes.contains(location) ? null : AppRoutes.market;
  }
  // Данные магазина ещё едут, а Маркет от них не зависит.
  if (status == SessionStatus.loading && location == AppRoutes.market) {
    return null;
  }
  final target = switch (status) {
    null || SessionStatus.loading => AppRoutes.loading,
    SessionStatus.needsShop => AppRoutes.onboarding,
    _ => null,
  };
  // Без магазина можно и зарегистрировать свой, и войти по приглашению.
  if (target == AppRoutes.onboarding && location == AppRoutes.join) {
    return null;
  }
  if (target != null) return location == target ? null : target;
  const gates = {
    AppRoutes.home,
    AppRoutes.welcome,
    AppRoutes.signIn,
    AppRoutes.loading,
    AppRoutes.onboarding,
    AppRoutes.join,
  };
  return gates.contains(location) ? AppRoutes.dashboard : null;
}

/// Гость смотрит Маркет без регистрации. Вышедший продавец попадает на
/// вход: ему на Маркете делать нечего.
String? _routeForGuest(String location, {required bool? welcomeSeen}) {
  final target = switch (welcomeSeen) {
    null => AppRoutes.loading,
    false => AppRoutes.welcome,
    true => switch (location) {
      AppRoutes.market || AppRoutes.signIn => location,
      AppRoutes.home ||
      AppRoutes.welcome ||
      AppRoutes.loading => AppRoutes.market,
      _ => AppRoutes.signIn,
    },
  };
  return target == location ? null : target;
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final isDev = env.isDev;
  // Без сервера (тесты, сборка без адресов) — только заглушка и витрина.
  final hasBackend = env.backend != null;
  final session = hasBackend ? _SessionListenable(ref) : null;

  final root = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: root,
    initialLocation: AppRoutes.home,
    refreshListenable: session,
    redirect: session == null
        ? null
        : (context, state) {
            final location = state.matchedLocation;
            if (location == AppRoutes.devComponents) return null;
            return routeForSession(
              session.status,
              location,
              welcomeSeen: session.welcomeSeen,
              gateOpen: session.gateOpen,
            );
          },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PlaceholderScreen(),
      ),
      if (hasBackend) ...[
        GoRoute(
          path: AppRoutes.welcome,
          builder: (context, state) => WelcomeScreen(
            onMarket: () =>
                unawaited(ref.read(welcomeSeenProvider.notifier).finish()),
            onShop: () {
              unawaited(ref.read(welcomeSeenProvider.notifier).finish());
              context.go(AppRoutes.signInShop);
            },
          ),
        ),
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) {
            final shop = state.uri.queryParameters['shop'] == '1';
            session!.wantsShop = shop;
            final l10n = AppLocalizations.of(context);
            return SignInScreen(
              title: shop ? l10n.signInShopTitle : null,
              subtitle: shop ? l10n.signInShopSubtitle : null,
              onClose: () => context.go(AppRoutes.market),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.loading,
          builder: (context, state) => LoadingScreen(
            onMarket: session!.status == SessionStatus.loading
                ? () => context.go(AppRoutes.market)
                : null,
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => OnboardingScreen(
            ownShop:
                session!.wantsShop || state.uri.queryParameters['shop'] == '1',
            // Новичку возвращаться некуда: он ещё не выбрал, кто он.
            onBack: session.status == SessionStatus.buyer
                ? () => context.go(AppRoutes.market)
                : null,
            onJoin: () => context.go(AppRoutes.join),
            onMarket: () => context.go(AppRoutes.market),
          ),
        ),
        GoRoute(
          path: AppRoutes.join,
          builder: (context, state) =>
              JoinScreen(onBack: () => context.go(AppRoutes.onboarding)),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => ShopStartLauncher(
            cashierPath: AppRoutes.cashier,
            receiptPath: AppRoutes.receipt,
            child: TorgNoticeHost(
              onOpen: (id) => context.push(AppRoutes.haggle(id)),
              child: AppShell(
                shell: shell,
                onNewSale: () => context.push('${AppRoutes.cashier}?scan=1'),
              ),
            ),
          ),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.dashboard,
                  builder: (context, state) => HomeScreen(
                    onTradeIn: () async {
                      final trade = await showTradeInSheet(context, null);
                      if (trade == null || !context.mounted) return;
                      ref
                          .read(cashierViewModelProvider.notifier)
                          .setTradeIn(trade);
                      unawaited(context.push(AppRoutes.cashier));
                    },
                    onShopMarket: () => context.push(AppRoutes.shopMarket),
                    onAssistant: () => context.push(AppRoutes.assistant),
                    onAnalytics: () => context.push(AppRoutes.analytics),
                    onPhotoReceipt: () => context.push(AppRoutes.photoReceipt),
                    onPeople: () => context.push(AppRoutes.people),
                    onReports: () => context.push(AppRoutes.reports),
                    onSettings: () => context.push(AppRoutes.more),
                    onDebts: () => context.go(AppRoutes.debts),
                    onTorg: (id) => context.push(
                      id == null ? AppRoutes.shopMarket : AppRoutes.haggle(id),
                    ),
                    onSpace: (torg) =>
                        context.push(torg ? AppRoutes.torg : AppRoutes.market),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.catalog,
                  builder: (context, state) => CatalogScreen(
                    onOpenProduct: (id) => context.push(AppRoutes.product(id)),
                    onAnalytics: () => context.push(AppRoutes.analytics),
                    onIncoming: () => _push(context, const IncomingScreen()),
                    onAction: (action) =>
                        unawaited(_stockAction(context, action)),
                  ),
                  routes: [
                    GoRoute(
                      path: 'new',
                      parentNavigatorKey: root,
                      builder: (context, state) =>
                          const GoodsFormScreen(toStock: true),
                    ),
                    GoRoute(
                      path: 'product/:id',
                      // Поверх вкладок: своя главная кнопка внизу
                      // и панель под ней спорили бы за палец.
                      parentNavigatorKey: root,
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        return ProductScreen(
                          productId: id,
                          onEdit: () => context.push(AppRoutes.productEdit(id)),
                          onClosed: () => context.pop(),
                          onOpenUnit: (unit) =>
                              context.push(AppRoutes.unit(unit)),
                          onSell: (variant) =>
                              unawaited(_sellVariant(context, ref, variant)),
                        );
                      },
                      routes: [
                        GoRoute(
                          path: 'edit',
                          parentNavigatorKey: root,
                          builder: (context, state) => ProductEditorScreen(
                            productId: state.pathParameters['id'],
                            onDone: () => context.pop(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.debts,
                  builder: (context, state) => MoneyScreen(
                    onReports: () => context.push(AppRoutes.reports),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.chats,
                  builder: (context, state) => ChatsScreen(
                    isTab: true,
                    onTorg: () => context.push(AppRoutes.shopMarket),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.people,
          builder: (context, state) =>
              PeopleScreen(onTeam: () => context.push(AppRoutes.team)),
        ),
        GoRoute(
          path: AppRoutes.assistant,
          builder: (context, state) => AssistantScreen(
            onCashier: () => context.push(AppRoutes.cashier),
            onReceipt: () => context.push(AppRoutes.receipt),
            onAnalytics: () => context.push(AppRoutes.analytics),
            onProduct: (id) => context.push(AppRoutes.product(id)),
            onPhoto: () => context.push(AppRoutes.photoReceipt),
            onOpen: (section) => _openSection(context, section),
          ),
        ),
        GoRoute(
          path: AppRoutes.photoReceipt,
          builder: (context, state) => const PhotoReceiptScreen(),
        ),
        GoRoute(
          path: AppRoutes.analytics,
          builder: (context, state) =>
              AnalyticsScreen(onReport: () => context.push(AppRoutes.reports)),
        ),
        GoRoute(
          path: AppRoutes.cashier,
          builder: (context, state) => CashierScreen(
            scan: state.uri.queryParameters['scan'] == '1',
            onReceipt: () => context.pushReplacement(AppRoutes.receipt),
          ),
        ),
        GoRoute(
          path: AppRoutes.more,
          builder: (context, state) =>
              MoreScreen(showcasePath: isDev ? AppRoutes.devComponents : null),
        ),
        GoRoute(
          path: AppRoutes.reports,
          builder: (context, state) => const ReportsScreen(),
        ),
        GoRoute(
          path: AppRoutes.torg,
          builder: (context, state) =>
              _market(context, session!, tab: MarketTab.torg),
        ),
        GoRoute(
          path: AppRoutes.market,
          builder: (context, state) => _market(context, session!),
        ),
        GoRoute(
          path: '/haggle/:id',
          builder: (context, state) =>
              HaggleScreen(requestId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: AppRoutes.shopMarket,
          builder: (context, state) => ShopMarketScreen(
            onOpenMarket: () => context.push(AppRoutes.market),
          ),
        ),
        GoRoute(
          path: AppRoutes.receipt,
          builder: (context, state) => ReceiptScreen(
            photo: state.extra as PhotoCodes?,
            onClose: () => context.pop(),
            onSale: () =>
                context.pushReplacement('${AppRoutes.cashier}?scan=1'),
          ),
        ),
        GoRoute(
          path: '/unit/:id',
          builder: (context, state) => UnitScreen(
            unitId: state.pathParameters['id']!,
            onSell: (unit) {
              ref
                  .read(cashierViewModelProvider.notifier)
                  .addUnit(unit.variant, unit.id, unit.imei1);
              unawaited(context.push(AppRoutes.cashier));
            },
          ),
        ),
        GoRoute(
          path: AppRoutes.team,
          builder: (context, state) => const TeamScreen(),
        ),
      ],
      // В prod маршрута нет вовсе: витрину нельзя открыть даже по ссылке.
      if (isDev)
        GoRoute(
          path: AppRoutes.devComponents,
          builder: (context, state) => const ComponentsShowcaseScreen(),
        ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    session?.dispose();
  });
  return router;
}

Future<void> _push(BuildContext context, Widget screen) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => screen));

/// Помощник открывает раздел: вкладки магазина сменяют экран, остальное
/// ложится сверху, и «назад» возвращает к помощнику.
void _openSection(BuildContext context, AssistantSection section) =>
    switch (section) {
      AssistantSection.stock => context.go(AppRoutes.catalog),
      AssistantSection.money => context.go(AppRoutes.debts),
      AssistantSection.chats => context.go(AppRoutes.chats),
      AssistantSection.cashier => unawaited(context.push(AppRoutes.cashier)),
      AssistantSection.receipt => unawaited(context.push(AppRoutes.receipt)),
      AssistantSection.analytics => unawaited(
        context.push(AppRoutes.analytics),
      ),
      AssistantSection.reports => unawaited(context.push(AppRoutes.reports)),
      AssistantSection.people => unawaited(context.push(AppRoutes.people)),
      AssistantSection.market => unawaited(context.push(AppRoutes.market)),
      AssistantSection.torg => unawaited(context.push(AppRoutes.torg)),
      AssistantSection.settings => unawaited(context.push(AppRoutes.more)),
    };

/// Меню «+» на складе.
Future<void> _stockAction(
  BuildContext context,
  StockMenuAction action,
) => switch (action) {
  StockMenuAction.receive => context.push(AppRoutes.receipt),
  StockMenuAction.photo => context.push(AppRoutes.photoReceipt),
  StockMenuAction.product => context.push(AppRoutes.productNew),
  StockMenuAction.transfer => _push(context, const MoveScreen(writeOff: false)),
  StockMenuAction.writeOff => _push(context, const MoveScreen(writeOff: true)),
  StockMenuAction.count => _push(context, const CountScreen()),
  StockMenuAction.excel => _push(context, const SpreadsheetScreen()),
};

/// Всё, от чего зависит первый экран: вход, приветствие и вход поверх
/// Маркета.
class _SessionListenable extends ChangeNotifier {
  new(Ref ref) {
    ref
      ..listen(sessionStatusProvider, (_, next) {
        status = next.value;
        notifyListeners();
      }, fireImmediately: true)
      ..listen(welcomeSeenProvider, (_, next) {
        // Метку не прочитали — не держим человека на загрузке.
        welcomeSeen = next.hasError ? true : next.value;
        notifyListeners();
      }, fireImmediately: true)
      ..listen(accountGateOpenProvider, (_, next) {
        gateOpen = next;
        notifyListeners();
      });
  }

  SessionStatus? status;
  bool? welcomeSeen;
  bool gateOpen = false;

  /// Входил, чтобы открыть магазин: выбор роли уже сделан.
  bool wantsShop = false;
}

/// Из Маркета — обратно в магазин.
void _toShop(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.dashboard);

/// Маркет для гостя, покупателя и продавца. Следит за сессией: войти можно
/// не покидая экрана.
Widget _market(
  BuildContext context,
  _SessionListenable session, {
  MarketTab tab = MarketTab.home,
}) => ListenableBuilder(
  listenable: session,
  builder: (_, _) => MarketScreen(
    initialTab: tab,
    // Выходить в магазин может только тот, у кого он есть.
    onExit: session.status == SessionStatus.ready
        ? () => _toShop(context)
        : null,
    account: AccountAvatar(onPressed: () => _openAccount(context, session)),
  ),
);

/// Аватар в Маркете: тот же «Аккаунт», что и на главной магазина. Гостю —
/// регистрация магазина и вход.
void _openAccount(BuildContext context, _SessionListenable session) {
  if (session.status == SessionStatus.signedOut) {
    unawaited(
      showGuestSheet(
        context,
        onOpenShop: () => context.go(AppRoutes.signInShop),
        onSignIn: () => context.go(AppRoutes.signIn),
      ),
    );
    return;
  }
  unawaited(
    showSpaceSheet(
      context,
      onShop: () => _toShop(context),
      onOpenShop: session.status == SessionStatus.ready
          ? null
          : () => context.go('${AppRoutes.onboarding}?shop=1'),
      onSpace: (torg) {
        if (torg) unawaited(context.push(AppRoutes.torg));
      },
      onPeople: () => context.push(AppRoutes.people),
      onReports: () => context.push(AppRoutes.reports),
      onShopMarket: () => context.push(AppRoutes.shopMarket),
      onSettings: () => context.push(AppRoutes.more),
    ),
  );
}

/// Товар без IMEI — в чек и сразу в кассу.
Future<void> _sellVariant(BuildContext context, Ref ref, String id) async {
  final all = await ref.read(stockRepositoryProvider).searchVariants('');
  final variant = all.where((v) => v.variantId == id).firstOrNull;
  if (variant == null || !context.mounted) return;
  ref.read(cashierViewModelProvider.notifier).addVariant(variant);
  unawaited(context.push(AppRoutes.cashier));
}
