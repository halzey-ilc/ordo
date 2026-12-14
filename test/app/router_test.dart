import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/app/router.dart';
import 'package:ordo/features/onboarding/onboarding.dart';

void main() {
  test('первый запуск: приветствие, потом Маркет без входа', () {
    expect(
      routeForSession(
        SessionStatus.signedOut,
        AppRoutes.home,
        welcomeSeen: null,
      ),
      AppRoutes.loading,
    );
    for (final from in [AppRoutes.home, AppRoutes.market, AppRoutes.loading]) {
      expect(
        routeForSession(SessionStatus.signedOut, from, welcomeSeen: false),
        AppRoutes.welcome,
      );
    }
    for (final from in [AppRoutes.home, AppRoutes.welcome, AppRoutes.loading]) {
      expect(
        routeForSession(SessionStatus.signedOut, from),
        AppRoutes.market,
        reason: from,
      );
    }
    expect(routeForSession(SessionStatus.signedOut, AppRoutes.market), isNull);
  });

  test('гостю закрыто всё, кроме Маркета и входа', () {
    for (final closed in [
      AppRoutes.dashboard,
      AppRoutes.cashier,
      AppRoutes.debts,
      AppRoutes.receipt,
      AppRoutes.reports,
      AppRoutes.shopMarket,
      AppRoutes.torg,
      AppRoutes.unit('1'),
    ]) {
      expect(
        routeForSession(SessionStatus.signedOut, closed),
        AppRoutes.signIn,
        reason: closed,
      );
    }
  });

  test('вход поверх Маркета: остаёмся на товаре до конца входа', () {
    for (final status in [
      SessionStatus.loading,
      SessionStatus.needsShop,
      SessionStatus.buyer,
      SessionStatus.ready,
    ]) {
      expect(
        routeForSession(status, AppRoutes.market, gateOpen: true),
        isNull,
        reason: status.name,
      );
    }
    expect(
      routeForSession(SessionStatus.needsShop, AppRoutes.home, gateOpen: true),
      AppRoutes.onboarding,
    );
  });

  test('с магазином приложение всегда открывается в магазине', () {
    for (final from in [AppRoutes.home, AppRoutes.signIn, AppRoutes.welcome]) {
      expect(
        routeForSession(SessionStatus.ready, from),
        AppRoutes.dashboard,
        reason: from,
      );
    }
    expect(routeForSession(SessionStatus.ready, AppRoutes.market), isNull);
  });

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
    // Из затянувшейся загрузки можно уйти в Маркет и остаться там.
    expect(routeForSession(SessionStatus.loading, AppRoutes.market), isNull);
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

  test('без выбора в Маркет не попасть: сначала «покупаю» или «магазин»', () {
    expect(
      routeForSession(SessionStatus.needsShop, AppRoutes.market),
      AppRoutes.onboarding,
    );
  });

  test('покупателю открыт только Маркет, экраны магазина закрыты', () {
    for (final open in [
      AppRoutes.market,
      AppRoutes.torg,
      AppRoutes.more,
      AppRoutes.onboarding,
      AppRoutes.join,
    ]) {
      expect(routeForSession(SessionStatus.buyer, open), isNull, reason: open);
    }
    for (final closed in [
      AppRoutes.home,
      AppRoutes.signIn,
      AppRoutes.loading,
      AppRoutes.dashboard,
      AppRoutes.cashier,
      AppRoutes.catalog,
      AppRoutes.debts,
      AppRoutes.chats,
      AppRoutes.people,
      AppRoutes.team,
      AppRoutes.reports,
      AppRoutes.analytics,
      AppRoutes.receipt,
      AppRoutes.photoReceipt,
      AppRoutes.assistant,
      AppRoutes.shopMarket,
      AppRoutes.unit('1'),
      AppRoutes.product('1'),
      AppRoutes.productNew,
    ]) {
      expect(
        routeForSession(SessionStatus.buyer, closed),
        AppRoutes.market,
        reason: closed,
      );
    }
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
