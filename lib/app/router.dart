import 'package:go_router/go_router.dart';
import 'package:ordo/app/env.dart';
import 'package:ordo/app/placeholder_screen.dart';
import 'package:ordo/design_system/showcase/components_showcase_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'router.g.dart';

/// Пути экранов. Строки путей живут только здесь, чтобы переход не ломался
/// от опечатки в другом файле.
abstract final class AppRoutes {
  static const home = '/';

  /// Витрина компонентов. Только в dev-сборке.
  static const devComponents = '/dev/components';
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final isDev = ref.watch(appEnvProvider).isDev;
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const PlaceholderScreen(),
      ),
      // В prod маршрута нет вовсе: витрину нельзя открыть даже по ссылке.
      if (isDev)
        GoRoute(
          path: AppRoutes.devComponents,
          builder: (context, state) => const ComponentsShowcaseScreen(),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
