import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/app/app_shell.dart';
import 'package:ordo/app/env.dart';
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
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Пути экранов. Строки путей живут только здесь, чтобы переход не ломался
/// от опечатки в другом файле.
abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';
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
  static String unit(String id) => '/unit/$id';
  static const productNew = '/catalog/new';
  static String product(String id) => '/catalog/product/$id';
  static String productEdit(String id) => '/catalog/product/$id/edit';
  static const team = '/team';

  /// Витрина компонентов. Только в dev-сборке.
  static const devComponents = '/dev/components';
}

/// Экран, на котором должен быть пользователь в данном состоянии сессии.
/// `null` — внутри приложения можно ходить свободно.
String? routeForSession(SessionStatus? status, String location) {
  final target = switch (status) {
    null || SessionStatus.loading => AppRoutes.loading,
    SessionStatus.signedOut => AppRoutes.signIn,
    SessionStatus.needsShop => AppRoutes.onboarding,
    SessionStatus.ready => null,
  };
  // Без магазина можно и зарегистрировать свой, и войти по приглашению.
  if (target == AppRoutes.onboarding &&
      (location == AppRoutes.join ||
          location == AppRoutes.market ||
          location == AppRoutes.torg)) {
    return null;
  }
  if (target != null) return location == target ? null : target;
  const gates = {
    AppRoutes.home,
    AppRoutes.signIn,
    AppRoutes.loading,
    AppRoutes.onboarding,
    AppRoutes.join,
  };
  return gates.contains(location) ? AppRoutes.dashboard : null;
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final isDev = env.isDev;
  // Без сервера (тесты, сборка без адресов) — только заглушка и витрина.
  final hasBackend = env.backend != null;
  final session = hasBackend
      ? _SessionListenable(
          ref.watch(onboardingRepositoryProvider).watchStatus(),
        )
      : null;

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
            return routeForSession(session.status, location);
          },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PlaceholderScreen(),
      ),
      if (hasBackend) ...[
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: AppRoutes.loading,
          builder: (context, state) => const LoadingScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => OnboardingScreen(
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
            child: AppShell(
              shell: shell,
              onNewSale: () => context.push('${AppRoutes.cashier}?scan=1'),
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
                    onScan: () => _scanStock(context, ref),
                    onIncoming: () => _push(context, const IncomingScreen()),
                    onAction: (action) =>
                        unawaited(_stockAction(context, action)),
                  ),
                  routes: [
                    GoRoute(
                      path: 'new',
                      parentNavigatorKey: root,
                      builder: (context, state) => ProductEditorScreen(
                        initialBarcode: state.uri.queryParameters['barcode'],
                        onDone: () => context.pop(),
                      ),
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
            onReceipt: (photo) =>
                context.pushReplacement(AppRoutes.receipt, extra: photo),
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
          builder: (context, state) => MarketScreen(
            initialTab: MarketTab.torg,
            onExit: () => _toShop(context),
            account: _marketAccount(context),
          ),
        ),
        GoRoute(
          path: AppRoutes.market,
          builder: (context, state) => MarketScreen(
            onExit: () => _toShop(context),
            account: _marketAccount(context),
          ),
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
            // Код из прихода: товар заполнится по общей базе штрихкодов.
            onCreateProduct: (code) => context.push(
              Uri(
                path: AppRoutes.productNew,
                queryParameters: {'barcode': code},
              ).toString(),
            ),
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

/// Скан на складе: телефон открывает карточку IMEI, штрихкод — товар.
Future<void> _scanStock(BuildContext context, Ref ref) => showScannerSheet(
  context,
  onCode: (code) async {
    final match = await ref.read(stockRepositoryProvider).lookup(code);
    if (!context.mounted) return false;
    final path = switch (match) {
      UnitMatch(:final unit) => AppRoutes.unit(unit.id),
      VariantMatch(:final variant) => AppRoutes.product(variant.productId),
      _ => null,
    };
    if (path == null) {
      await scanFeedback(ok: false);
      return false;
    }
    await scanFeedback(ok: true);
    if (!context.mounted) return false;
    Navigator.of(context).pop();
    await context.push(path);
    return false;
  },
);

/// Последнее состояние сессии для маршрутизатора.
class _SessionListenable extends ChangeNotifier {
  new(Stream<SessionStatus> stream) {
    _subscription = stream.listen((value) {
      status = value;
      notifyListeners();
    });
  }

  SessionStatus? status;
  late final StreamSubscription<SessionStatus> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

/// Из Маркета — обратно в магазин.
void _toShop(BuildContext context) =>
    context.canPop() ? context.pop() : context.go(AppRoutes.dashboard);

/// Аватар в Маркете: тот же «Аккаунт», что и на главной магазина.
Widget _marketAccount(BuildContext context) => AccountAvatar(
  onPressed: () => showSpaceSheet(
    context,
    onShop: () => _toShop(context),
    onSpace: (torg) {
      if (torg) unawaited(context.push(AppRoutes.torg));
    },
    onPeople: () => context.push(AppRoutes.people),
    onReports: () => context.push(AppRoutes.reports),
    onShopMarket: () => context.push(AppRoutes.shopMarket),
    onSettings: () => context.push(AppRoutes.more),
  ),
);

/// Товар без IMEI — в чек и сразу в кассу.
Future<void> _sellVariant(BuildContext context, Ref ref, String id) async {
  final all = await ref.read(stockRepositoryProvider).searchVariants('');
  final variant = all.where((v) => v.variantId == id).firstOrNull;
  if (variant == null || !context.mounted) return;
  ref.read(cashierViewModelProvider.notifier).addVariant(variant);
  unawaited(context.push(AppRoutes.cashier));
}
