import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/market/data/market_providers.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'market_view_model.g.dart';

/// Разворачивает результат: ошибка становится ошибкой провайдера, экран
/// показывает её и кнопку «Повторить».
T _unwrap<T>(Result<T, MarketFailure> result) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw failure,
};

/// Поиск по витринам. Пустой запрос — всё, что есть.
@riverpod
Future<List<MarketOffer>> marketSearch(Ref ref, String query) =>
    ref.watch(marketRepositoryProvider).search(query).then(_unwrap);

@riverpod
Future<List<MarketOffer>> shopShowcase(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).search('', orgId: orgId).then(_unwrap);

@riverpod
Future<List<MarketOrder>> myOrders(Ref ref) async {
  // Гость: броней нет и быть не может, сервер не спрашиваем.
  if (ref.watch(currentUserIdProvider) == null) return const [];
  final repository = ref.watch(marketRepositoryProvider);
  return await repository.myOrders().then(_unwrap);
}

@riverpod
Future<List<TorgRequest>> myRequests(Ref ref) async {
  if (ref.watch(currentUserIdProvider) == null) return const [];
  final repository = ref.watch(marketRepositoryProvider);
  return await repository.myRequests().then(_unwrap);
}

@riverpod
Future<List<ShopOrder>> shopOrders(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).shopOrders(orgId).then(_unwrap);

@riverpod
Future<List<ShopRequest>> shopRequests(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).openRequests(orgId).then(_unwrap);

@riverpod
Future<MarketSettings> marketSettings(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).settings(orgId).then(_unwrap);

@riverpod
Future<Map<String, ShopHours>> shopHours(Ref ref) =>
    ref.watch(marketRepositoryProvider).shopHours().then(_unwrap);

@riverpod
Future<ShopContact> shopContact(Ref ref, String orgId) async {
  // Гостю сервер контакты не отдаёт: номер виден после входа.
  if (ref.watch(currentUserIdProvider) == null) return const ShopContact();
  final repository = ref.watch(marketRepositoryProvider);
  return await repository.shopContact(orgId).then(_unwrap);
}

/// Телефон покупателя по его брони: сервер отдаёт номер вместе с бронью.
@riverpod
Future<String?> orderPhone(Ref ref, String orgId, String orderId) async {
  final orders = await ref.watch(shopOrdersProvider(orgId).future);
  return orders.where((o) => o.id == orderId).firstOrNull?.buyerPhone;
}

@riverpod
Future<List<MarketEvent>> marketFeed(Ref ref) =>
    ref.watch(marketRepositoryProvider).feed().then(_unwrap);

/// Ключ — id вариантов через запятую: список сравнивался бы по ссылке, и
/// экран запрашивал бы историю на каждой перерисовке.
@riverpod
Future<List<PricePoint>> priceHistory(Ref ref, String variantIds) => ref
    .watch(marketRepositoryProvider)
    .priceHistory(variantIds.split(','))
    .then(_unwrap);
