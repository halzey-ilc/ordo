import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'torg_desk.g.dart';

/// Что сейчас в Торге ждёт магазин.
@immutable
final class TorgDeskState {
  const new({
    this.orgId,
    this.loaded = false,
    this.waiting = const [],
    this.seen = const {},
    this.later = const {},
    this.notice,
    this.deal,
  });

  final String? orgId;
  final bool loaded;

  /// Ход за магазином: строка на «Сегодня».
  final List<ShopRequest> waiting;

  /// О чём уже сказали: одна просьба — одна карточка.
  final Set<String> seen;

  /// Отложенные: когда напомнить.
  final Map<String, DateTime> later;

  /// Карточка поверх экрана.
  final ShopRequest? notice;

  /// Только что состоявшаяся сделка: поздравляем.
  final ShopRequest? deal;

  /// Новая просьба того же покупателя — новое событие.
  static String keyOf(ShopRequest r) =>
      '${r.id}:${r.countered ? r.buyerPrice!.amountMinor : r.myStatus}';

  /// Состояние после свежего ответа сервера.
  TorgDeskState take(
    List<ShopRequest> requests, {
    required bool manager,
    required DateTime now,
  }) {
    // Цену выше порога отпускает только владелец: продавца не дёргаем.
    final next = [
      for (final r in requests)
        if (r.needsAnswer && (manager || !r.awaitingApproval)) r,
    ];
    final fresh = next.where((r) {
      final key = keyOf(r);
      final remind = later[key];
      return remind == null ? !seen.contains(key) : !now.isBefore(remind);
    }).firstOrNull;
    final shown = notice == null
        ? null
        : next.where((r) => keyOf(r) == keyOf(notice!)).firstOrNull;
    final won = [
      for (final r in requests)
        if (r.won) r,
    ];
    final card = shown ?? fresh;
    return TorgDeskState(
      orgId: orgId,
      loaded: true,
      waiting: next,
      seen: {
        ...seen,
        if (card != null) keyOf(card),
        for (final r in won) 'won:${r.id}',
      },
      later: {
        for (final MapEntry(:key, :value) in later.entries)
          if (card == null || key != keyOf(card)) key: value,
      },
      notice: card,
      // Старые сделки при запуске не поздравляем.
      deal:
          deal ??
          (loaded
              ? won.where((r) => !seen.contains('won:${r.id}')).firstOrNull
              : null),
    );
  }

  TorgDeskState _with({
    Map<String, DateTime>? later,
    bool notice = true,
    bool deal = true,
  }) => TorgDeskState(
    orgId: orgId,
    loaded: loaded,
    waiting: waiting,
    seen: seen,
    later: later ?? this.later,
    notice: notice ? this.notice : null,
    deal: deal ? this.deal : null,
  );
}

/// Следит за Торгом, пока приложение открыто: спрашивает сервер и решает,
/// о чём сказать продавцу.
@riverpod
class TorgDesk extends _$TorgDesk {
  static const _period = Duration(seconds: 10);
  static const remindAfter = Duration(minutes: 3);

  @override
  TorgDeskState build() {
    final org = ref.watch(currentLocationProvider.select((l) => l?.orgId));
    if (org == null) return const TorgDeskState();
    final previous = stateOrNull;
    final mine = previous?.orgId == org ? previous! : TorgDeskState(orgId: org);
    // Витрина закрыта — покупатели магазин не видят, и торга нет.
    final open = ref.watch(
      marketSettingsProvider(org)
          .select((s) => s.value?.showcaseEnabled ?? false),
    );
    if (!open) return TorgDeskState(orgId: org);

    void refresh() {
      final life = WidgetsBinding.instance.lifecycleState;
      if (life != null && life != AppLifecycleState.resumed) return;
      ref.invalidate(shopRequestsProvider(org));
    }

    final timer = Timer.periodic(_period, (_) => refresh());
    final listener = AppLifecycleListener(onResume: refresh);
    ref
      ..onDispose(timer.cancel)
      ..onDispose(listener.dispose);

    final manager = ref.watch(isManagerProvider).value ?? false;
    final requests = ref.watch(shopRequestsProvider(org)).value;
    if (requests == null) return mine;
    return mine.take(requests, manager: manager, now: DateTime.now());
  }

  /// «Позже»: напомним через [remindAfter], если покупатель ещё ждёт.
  void later() {
    final notice = state.notice;
    if (notice == null) return;
    state = state._with(
      notice: false,
      later: {
        ...state.later,
        TorgDeskState.keyOf(notice): DateTime.now().add(remindAfter),
      },
    );
  }

  /// Продавец уже занялся: карточка больше не нужна.
  void seen() => state = state._with(notice: false);

  void celebrated() => state = state._with(deal: false);

  /// Ответить покупателю ценой [price].
  Future<Result<void, MarketFailure>> answer(
    ShopRequest request,
    Money price, {
    String? variantId,
    String? perk,
  }) async {
    final place = ref.read(currentLocationProvider);
    if (place == null) return const Err(MarketNotAllowed());
    final repository = ref.read(marketRepositoryProvider);
    final variant = variantId ?? request.variantId;
    final result = request.awaitingApproval && price == request.myPrice
        ? await repository.approveOffer(
            requestId: request.id,
            orgId: place.orgId,
          )
        : await repository.makeOffer(
            requestId: request.id,
            orgId: place.orgId,
            price: price,
            variantId: variant,
            locationId: variant == null ? null : request.locationId ?? place.id,
            perk: perk,
          );
    // При отказе экран тоже показывает устаревшее: запрос мог закрыться.
    if (ref.mounted) ref.invalidate(shopRequestsProvider(place.orgId));
    return result;
  }
}
