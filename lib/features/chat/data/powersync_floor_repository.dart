import 'package:logging/logging.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/data/powersync_chat_repository.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/floor.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('floor');

// Мои магазины — те, чьи точки есть на устройстве.
const _myOrgs = 'SELECT org_id FROM locations';

/// Группа этажа поверх локальной базы PowerSync и функций сервера.
final class PowerSyncFloorRepository implements FloorRepository {
  new({required this._db, required this._rpc, String Function()? newId})
    : _newId = newId ?? uuid.v4;

  final PowerSyncDatabase _db;
  final ChatRpc _rpc;
  final String Function() _newId;

  @override
  Future<Result<FloorInvite, ChatFailure>> createFloor(String title) {
    final id = _newId();
    return _call('chat_floor_create', {
      'p': {'id': id, 'title': title.trim()},
    }, (data) => (chatId: id, code: data! as String));
  }

  @override
  Future<Result<String, ChatFailure>> joinFloor(String code) async {
    final joined = await _call('chat_join', {
      'p': {'code': code.trim().toUpperCase()},
    }, (data) => data as String?);
    // Незнакомый код сервер отдаёт пустым ответом.
    return switch (joined) {
      Ok(:final value?) => Ok(value),
      Ok() => const Err(FloorRejected(FloorRejection.unknownCode)),
      Err(:final failure) => Err(failure),
    };
  }

  @override
  Stream<Map<String, ChatOffer>> watchOffers(String chatId) => _db
      .watch(
        '''
        SELECT o.*, o.org_id IN ($_myOrgs) AS own
        FROM chat_offers o WHERE o.chat_id = ?
        ''',
        parameters: [chatId],
        triggerOnTables: const ['chat_offers', 'locations'],
      )
      .map(
        (rows) => {
          for (final row in rows)
            row['id']! as String: ChatOffer(
              id: row['id']! as String,
              chatId: chatId,
              title: row['title'] as String? ?? '',
              orgName: row['org_name'] as String? ?? '',
              locationName: row['location_name'] as String? ?? '',
              qty: (row['qty'] as num?)?.toInt() ?? 0,
              qtyLeft: (row['qty_left'] as num?)?.toInt() ?? 0,
              price: _money(row['price_minor'], row['currency']),
              ownShop: row['own'] == 1,
            ),
        },
      );

  @override
  Stream<Map<String, InterstoreDeal>> watchDeals(String chatId) => _db
      .watch(
        '''
        SELECT d.*, m.display_name AS taker
        FROM interstore_deals d
        LEFT JOIN chat_members m
          ON m.chat_id = d.chat_id AND m.user_id = d.taken_by
        WHERE d.chat_id = ?
        ''',
        parameters: [chatId],
        triggerOnTables: const ['interstore_deals', 'chat_members'],
      )
      .map(
        (rows) => {for (final row in rows) row['id']! as String: _deal(row)},
      );

  @override
  Stream<List<InterstoreDeal>> watchPayables() => _db
      .watch(
        '''
        SELECT d.*, NULL AS taker FROM interstore_deals d
        WHERE d.status = 'open' AND d.buyer_org_id IN ($_myOrgs)
        ORDER BY d.created_at DESC
        ''',
        triggerOnTables: const ['interstore_deals', 'locations'],
      )
      .map((rows) => [for (final row in rows) _deal(row)]);

  @override
  Future<Result<String, ChatFailure>> postOffer({
    required String chatId,
    required String locationId,
    required String variantId,
    required int qty,
    required Money price,
  }) => _call('chat_offer_post', {
    'p': {
      'id': _newId(),
      'chat_id': chatId,
      'location_id': locationId,
      'variant_id': variantId,
      'qty': qty,
      'price_minor': price.amountMinor,
    },
  }, (data) => data! as String);

  @override
  Future<Result<String, ChatFailure>> takeOffer({
    required String offerId,
    required String locationId,
    required int qty,
  }) => _call('chat_offer_take', {
    'p': {
      'id': _newId(),
      'offer_id': offerId,
      'location_id': locationId,
      'qty': qty,
    },
  }, (data) => data! as String);

  InterstoreDeal _deal(Map<String, Object?> row) => InterstoreDeal(
    id: row['id']! as String,
    chatId: row['chat_id']! as String,
    title: row['title'] as String? ?? '',
    qty: (row['qty'] as num?)?.toInt() ?? 0,
    sellerName: row['seller_org_name'] as String? ?? '',
    buyerName: row['buyer_org_name'] as String? ?? '',
    amount: _money(row['amount_minor'], row['currency']),
    paid: _money(row['paid_minor'], row['currency']),
    open: row['status'] != 'paid',
    createdAt:
        DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
        DateTime.now(),
    takerName: row['taker'] as String?,
  );

  static Money _money(Object? minor, Object? currency) => Money(
    (minor as num?)?.toInt() ?? 0,
    Currency.fromCode(currency as String? ?? 'KGS') ?? Currency.kgs,
  );

  Future<Result<T, ChatFailure>> _call<T>(
    String function,
    Map<String, Object?> params,
    T Function(Object? data) map,
  ) async {
    try {
      return Ok(map(await _rpc(function, params)));
    } on PostgrestException catch (e) {
      _log.info('$function: ${e.code} ${e.message}');
      return Err(switch (e.code) {
        '42501' => const ChatNotAllowed(),
        'P0001' => FloorRejected(FloorRejection.fromMessage(e.message)),
        _ => ChatInvalid(e.message),
      });
    } on Exception catch (e) {
      _log.info('$function: нет связи', e);
      return const Err(ChatOffline());
    }
  }
}
