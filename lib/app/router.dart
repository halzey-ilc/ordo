import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/placeholder_screen.dart';
import 'package:ordo/design_system/showcase/components_showcase_screen.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/catalog/catalog.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Пути экранов. Строки путей живут только здесь, чтобы переход не ломался
/// от опечатки в другом файле.
abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const catalog = '/catalog';

  /// Витрина компонентов. Только в dev-сборке.
  static const devComponents = '/dev/components';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final env = ref.watch(appEnvProvider);
  final isDev = env.isDev;
  // Без сервера (тесты, сборка без адресов) — только заглушка и витрина.
  final auth = env.backend == null ? null : ref.watch(authRepositoryProvider);
  final authChanges = auth == null ? null : _StreamListenable(auth.watchUser());

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authChanges,
    redirect: auth == null
        ? null
        : (context, state) {
            final location = state.matchedLocation;
            if (location == AppRoutes.devComponents) return null;
            if (auth.currentUser == null) {
              return location == AppRoutes.signIn ? null : AppRoutes.signIn;
            }
            return location == AppRoutes.catalog ? null : AppRoutes.catalog;
          },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PlaceholderScreen(),
      ),
      if (auth != null) ...[
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) => const SignInScreen(),
        ),
        GoRoute(
          path: AppRoutes.catalog,
          builder: (context, state) => CatalogScreen(
            onOpenShowcase: isDev
                ? () => context.push(AppRoutes.devComponents)
                : null,
          ),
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
    authChanges?.dispose();
  });
  return router;
}

/// Сообщает маршрутизатору о входе и выходе пользователя.
class _StreamListenable extends ChangeNotifier {
  new(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
