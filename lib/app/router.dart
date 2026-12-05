import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/placeholder_screen.dart';
import 'package:ordo/design_system/showcase/components_showcase_screen.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:ordo/features/onboarding/onboarding.dart';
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
  static const catalog = '/catalog';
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
  if (target == AppRoutes.onboarding && location == AppRoutes.join) {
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
  return gates.contains(location) ? AppRoutes.catalog : null;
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

  final router = GoRouter(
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
          builder: (context, state) =>
              OnboardingScreen(onJoin: () => context.go(AppRoutes.join)),
        ),
        GoRoute(
          path: AppRoutes.join,
          builder: (context, state) =>
              JoinScreen(onBack: () => context.go(AppRoutes.onboarding)),
        ),
        GoRoute(
          path: AppRoutes.catalog,
          builder: (context, state) => CatalogScreen(
            onOpenProduct: (id) => context.push(AppRoutes.product(id)),
            onAddProduct: () => context.push(AppRoutes.productNew),
            onOpenShowcase: isDev
                ? () => context.push(AppRoutes.devComponents)
                : null,
            onOpenTeam: () => context.push(AppRoutes.team),
          ),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) =>
                  ProductEditorScreen(onDone: () => context.pop()),
            ),
            GoRoute(
              path: 'product/:id',
              builder: (context, state) {
                final id = state.pathParameters['id']!;
                return ProductScreen(
                  productId: id,
                  onEdit: () => context.push(AppRoutes.productEdit(id)),
                  onClosed: () => context.pop(),
                );
              },
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => ProductEditorScreen(
                    productId: state.pathParameters['id'],
                    onDone: () => context.pop(),
                  ),
                ),
              ],
            ),
          ],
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
