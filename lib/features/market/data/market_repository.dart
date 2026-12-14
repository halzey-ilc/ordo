import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:powersync/powersync.dart' show uuid;
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('market');

/// Вызов серверной функции; в тестах подменяется.
typedef MarketRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// Маркет и Торг работают онлайн: цены и остатки других магазинов живут
/// только на сервере, поэтому здесь нет локальной базы.
final class MarketRepository {
  new({required this._rpc, String Function()? newId})
    : _newId = newId ?? uuid.v4;

  factory supabase(SupabaseClient client) => MarketRepository(
    rpc: (function, params) => client.rpc<Object?>(function, params: params),
  );

  final MarketRpc _rpc;
  final String Function() _newId;

  Future<Result<T, MarketFailure>> _call<T>(
    String function,
    Map<String, Object?> params,
    T Function(Object? data) map,
  ) async {
    try {
      return Ok(map(await _rpc(function, params)));
    } on PostgrestException catch (e) {
      _log.info('$function: ${e.message}');
      return Err(mapError(e.code, e.message));
    } on Exception catch (e) {
      _log.info('$function: нет связи', e);
      return const Err(MarketNetworkError());
    }
  }

  static List<Map<String, Object?>> _rows(Object? data) => [
    for (final row in data as List<Object?>? ?? const [])
      (row! as Map).cast<String, Object?>(),
  ];

  /// Тексты `raise exception` из 0009_market.
  @visibleForTesting
  static MarketFailure mapError(String? code, String message) =>
      switch (message) {
        'not_available' => const MarketNotAvailable(),
        'request_closed' => const MarketRequestClosed(),
        'too_many_asks' => const MarketTooManyAsks(),
        'below_min_price' => const MarketBelowMinPrice(),
        'invalid_imei' => const MarketInvalidImei(),
        _ when code == '42501' => const MarketNotAllowed(),
        _ => MarketUnexpected(message),
      };

  Future<Result<List<MarketOffer>, MarketFailure>> search(
    String query, {
    String? orgId,
  }) => _call('market_search', {
    'p_query': query.trim(),
    'p_org': ?orgId,
    'p_limit': 300,
  }, (data) => _rows(data).map(MarketOffer.fromRow).toList());

  Future<Result<MarketOrder, MarketFailure>> placeOrder(
    MarketOffer offer, {
    String? torgOfferId,
  }) async {
    final id = _newId();
    final placed = await _call('market_place_order', {
      'p': {
        'id': id,
        'variant_id': offer.variantId,
        'location_id': offer.locationId,
        'offer_id': ?torgOfferId,
      },
    }, (data) => _rows(data).first);
    return switch (placed) {
      Ok(:final value) => Ok(
        MarketOrder(
          id: id,
          status: OrderStatus.newOrder,
          code: value['code'] as String? ?? '',
          total: moneyFrom(value['total_minor'], offer.price.currency.code),
          createdAt: DateTime.now(),
          shopName: offer.shopName,
          locationName: offer.locationName,
          locationAddress: offer.locationAddress,
          productName: offer.productName,
          variantName: offer.variantName,
          warrantyMonths: offer.warrantyMonths,
          orgId: offer.orgId,
        ),
      ),
      Err(:final failure) => Err(failure),
    };
  }

  Future<Result<List<MarketOrder>, MarketFailure>> myOrders() => _call(
    'market_my_orders',
    {},
    (data) => _rows(data).map(MarketOrder.fromRow).toList(),
  );

  Future<Result<void, MarketFailure>> setOrderStatus(
    String orderId,
    OrderStatus status, {
    String? serialUnitId,
  }) => _call('market_set_order_status', {
    'p_id': orderId,
    'p_status': status.code,
    'p_serial_unit_id': serialUnitId,
  }, (_) {});

  Future<Result<String, MarketFailure>> createRequest(TorgDraft draft) {
    final id = _newId();
    return _call('torg_create_request', {
      'p': {
        'id': id,
        'text': draft.text,
        'kind': draft.kind.code,
        'model': ?draft.model,
        'budget_minor': ?draft.budget?.amountMinor,
        'when': ?draft.when,
        'trade_in': ?draft.tradeIn,
      },
    }, (_) => id);
  }

  Future<Result<List<TorgRequest>, MarketFailure>> myRequests() => _call(
    'torg_my_requests',
    {},
    (data) => _rows(data).map(TorgRequest.fromRow).toList(),
  );

  Future<Result<List<TorgOffer>, MarketFailure>> offers(String requestId) =>
      _call('torg_offers', {
        'p_request': requestId,
      }, (data) => _rows(data).map(TorgOffer.fromRow).toList());

  /// Покупатель просит магазин уступить до [price].
  Future<Result<void, MarketFailure>> askPrice(String offerId, Money price) =>
      _call('torg_ask_price', {
        'p': {'offer_id': offerId, 'price_minor': price.amountMinor},
      }, (_) {});

  Future<Result<void, MarketFailure>> acceptOffer(String offerId) =>
      _call('torg_accept_offer', {'p_offer': offerId}, (_) {});

  Future<Result<List<ShopOrder>, MarketFailure>> shopOrders(String orgId) =>
      _call('market_shop_orders', {
        'p_org': orgId,
      }, (data) => _rows(data).map(ShopOrder.fromRow).toList());

  Future<Result<List<ShopRequest>, MarketFailure>> openRequests(String orgId) =>
      _call('torg_open_requests', {
        'p_org': orgId,
      }, (data) => _rows(data).map(ShopRequest.fromRow).toList());

  Future<Result<void, MarketFailure>> makeOffer({
    required String requestId,
    required String orgId,
    required Money price,
    String? variantId,
    String? locationId,
    String? perk,
  }) => _call('torg_make_offer', {
    'p': {
      'request_id': requestId,
      'org_id': orgId,
      'price_minor': price.amountMinor,
      'variant_id': ?variantId,
      'location_id': ?locationId,
      'perk': ?perk,
    },
  }, (_) {});

  Future<Result<MarketSettings, MarketFailure>> settings(String orgId) => _call(
    'market_get_settings',
    {'p_org': orgId},
    (data) =>
        _rows(data).map(MarketSettings.fromRow).firstOrNull ??
        const MarketSettings(),
  );

  Future<Result<void, MarketFailure>> saveSettings(
    String orgId,
    MarketSettings settings,
  ) => _call('market_save_settings', {
    'p': {
      'org_id': orgId,
      'showcase_enabled': settings.showcaseEnabled,
      'agent_enabled': settings.agentEnabled,
      'max_discount_pct': settings.maxDiscountPct,
      'gift': settings.gift,
      'min_margin_pct': settings.minMarginPct,
      'max_discount_minor': settings.maxDiscount.amountMinor,
      'ask_from_minor': settings.askFrom?.amountMinor,
    },
  }, (_) {});

  Future<Result<ShopContact, MarketFailure>> shopContact(String orgId) =>
      _call('market_shop_contact', {'p_org': orgId}, (data) {
        final row = _rows(data).firstOrNull ?? const {};
        return ShopContact(
          phone: row['phone'] as String?,
          replyMinutes: (row['reply_minutes'] as num?)?.toInt(),
          name: row['name'] as String?,
          online: row['online'] == true,
        );
      });

  /// Номер и имя для покупателей; пустое — убрать.
  Future<Result<void, MarketFailure>> setContact(
    String orgId, {
    required String phone,
    required String name,
  }) => _call('market_set_contact', {
    'p': {'org_id': orgId, 'phone': phone, 'name': name},
  }, (_) {});

  /// Часы работы витрин по магазинам.
  Future<Result<Map<String, ShopHours>, MarketFailure>> shopHours() =>
      _call('market_hours', const {}, (data) {
        return {
          for (final row in _rows(data))
            row['org_id']! as String: ShopHours(
              opens: row['opens_at']! as String,
              closes: row['closes_at']! as String,
            ),
        };
      });

  /// `null` — убрать часы.
  Future<Result<void, MarketFailure>> setHours(
    String orgId,
    ShopHours? hours,
  ) => _call('market_set_hours', {
    'p': {
      'org_id': orgId,
      'opens_at': hours?.opens,
      'closes_at': hours?.closes,
    },
  }, (_) {});

  Future<Result<List<PricePoint>, MarketFailure>> priceHistory(
    List<String> variantIds,
  ) => _call(
    'market_price_history',
    {'p_variants': variantIds},
    (data) => [
      for (final row in _rows(data))
        PricePoint(
          variantId: row['variant_id']! as String,
          price: moneyFrom(row['price_minor'], row['currency']),
          at: dateFrom(row['created_at']) ?? DateTime.now(),
        ),
    ],
  );

  Future<Result<List<MarketEvent>, MarketFailure>> feed() => _call(
    'market_feed',
    {},
    (data) => _rows(data).map(MarketEvent.fromRow).toList(),
  );

  /// «Отдать за …»: цена агента выше порога уходит покупателю.
  Future<Result<void, MarketFailure>> approveOffer({
    required String requestId,
    required String orgId,
  }) => _call('torg_approve_offer', {
    'p': {'request_id': requestId, 'org_id': orgId},
  }, (_) {});

  /// Пробный торг: что агент ответил бы на модель. `null` — такого товара
  /// в наличии нет.
  Future<Result<AgentTrial?, MarketFailure>> tryAgent(
    String orgId,
    String model,
  ) => _call('torg_agent_try', {
    'p_org': orgId,
    'p_model': model,
  }, (data) => _rows(data).map(AgentTrial.fromRow).firstOrNull);

  Future<Result<ItemPassport, MarketFailure>> passport(String imei) => _call(
    'item_passport',
    {'p_imei': imei},
    (data) => ItemPassport.fromJson((data! as Map).cast<String, Object?>()),
  );
}
