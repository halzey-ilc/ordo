import 'package:ordo/core/result/result.dart';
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
Future<List<MarketOrder>> myOrders(Ref ref) =>
    ref.watch(marketRepositoryProvider).myOrders().then(_unwrap);

@riverpod
Future<List<TorgRequest>> myRequests(Ref ref) =>
    ref.watch(marketRepositoryProvider).myRequests().then(_unwrap);

@riverpod
Future<List<ShopOrder>> shopOrders(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).shopOrders(orgId).then(_unwrap);

@riverpod
Future<List<ShopRequest>> shopRequests(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).openRequests(orgId).then(_unwrap);

@riverpod
Future<MarketSettings> marketSettings(Ref ref, String orgId) =>
    ref.watch(marketRepositoryProvider).settings(orgId).then(_unwrap);
