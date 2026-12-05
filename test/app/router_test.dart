import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/app/router.dart';
import 'package:ordo/features/onboarding/onboarding.dart';

void main() {
  test('без входа — на экран входа', () {
    expect(
      routeForSession(SessionStatus.signedOut, AppRoutes.catalog),
      AppRoutes.signIn,
    );
    expect(routeForSession(SessionStatus.signedOut, AppRoutes.signIn), isNull);
  });

  test('пока данные не загружены — экран загрузки', () {
    expect(routeForSession(null, AppRoutes.home), AppRoutes.loading);
    expect(
      routeForSession(SessionStatus.loading, AppRoutes.signIn),
      AppRoutes.loading,
    );
  });

  test('нет магазина — онбординг', () {
    expect(
      routeForSession(SessionStatus.needsShop, AppRoutes.catalog),
      AppRoutes.onboarding,
    );
  });

  test('нет магазина — можно войти по приглашению, но не в команду', () {
    expect(routeForSession(SessionStatus.needsShop, AppRoutes.join), isNull);
    expect(
      routeForSession(SessionStatus.signedOut, AppRoutes.join),
      AppRoutes.signIn,
    );
    expect(
      routeForSession(SessionStatus.needsShop, AppRoutes.team),
      AppRoutes.onboarding,
    );
  });

  test('магазин есть — из входа и онбординга в каталог, внутри свободно', () {
    for (final gate in [
      AppRoutes.home,
      AppRoutes.signIn,
      AppRoutes.loading,
      AppRoutes.onboarding,
      AppRoutes.join,
    ]) {
      expect(routeForSession(SessionStatus.ready, gate), AppRoutes.dashboard);
    }
    expect(routeForSession(SessionStatus.ready, AppRoutes.catalog), isNull);
  });
}
