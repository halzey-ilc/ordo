import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/data/powersync_floor_repository.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncFloorRepository repo;
  final calls = <(String, Map<String, Object?>)>[];
  Object? Function(String) rpc = (_) => null;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_floor_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    calls.clear();
    rpc = (_) => null;
    repo = PowerSyncFloorRepository(
      db: db,
      rpc: (function, params) async {
        calls.add((function, params));
        return rpc(function);
      },
      newId: () => 'new-id',
    );
    // Моя точка — магазин org-me. Карточки: моя и соседа.
    await db.execute(
      'INSERT INTO locations (id, org_id, name) VALUES '
      "('loc-me', 'org-me', 'ЦУМ')",
    );
    await db.execute(
      'INSERT INTO chat_offers (id, chat_id, org_id, location_id, variant_id, '
      'title, org_name, location_name, qty, qty_left, price_minor, currency) '
      'VALUES '
      "('o-mine', 'f1', 'org-me', 'loc-me', 'v1', 'Чехол', 'Smart Point', "
      "'ЦУМ', 5, 5, 50000, 'KGS'), "
      "('o-other', 'f1', 'org-x', 'loc-x', 'v2', 'iPhone 15 Pro 256', "
      "'iStore', "
      "'бутик 314', 2, 0, 9100000, 'KGS')",
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('карточки: свою не забрать, разобранная помечена', () async {
    final offers = await repo.watchOffers('f1').first;
    expect(offers['o-mine']!.ownShop, isTrue);
    expect(offers['o-other']!.ownShop, isFalse);
    expect(offers['o-other']!.soldOut, isTrue);
    expect(offers['o-other']!.price, const Money(9100000, Currency.kgs));
  });

  test('«Мы должны»: открытые сделки, где мой магазин покупатель', () async {
    await db.execute(
      'INSERT INTO interstore_deals (id, chat_id, offer_id, seller_org_id, '
      'seller_org_name, buyer_org_id, buyer_org_name, title, qty, '
      'amount_minor, paid_minor, currency, status, created_at) VALUES '
      "('d1', 'f1', 'o-other', 'org-x', 'iStore', 'org-me', 'Smart Point', "
      "'iPhone', 1, 9100000, 1000000, 'KGS', 'open', '2026-12-11T10:00:00Z'), "
      "('d2', 'f1', 'o-other', 'org-x', 'iStore', 'org-me', 'Smart Point', "
      "'iPhone', 1, 9100000, 9100000, 'KGS', 'paid', '2026-12-11T09:00:00Z'), "
      "('d3', 'f1', 'o-mine', 'org-me', 'Smart Point', 'org-x', 'iStore', "
      "'Чехол', 1, 50000, 0, 'KGS', 'open', '2026-12-11T08:00:00Z')",
    );
    final payables = await repo.watchPayables().first;
    expect(payables.map((d) => d.id), ['d1']);
    expect(payables.single.left, const Money(8100000, Currency.kgs));
  });

  test('сделка уходит на сервер с id устройства', () async {
    rpc = (_) => 'new-id';
    final result = await repo.takeOffer(
      offerId: 'o-other',
      locationId: 'loc-me',
      qty: 1,
    );
    expect(result, isA<Ok<String, ChatFailure>>());
    expect(calls.single.$1, 'chat_offer_take');
    expect(calls.single.$2['p'], {
      'id': 'new-id',
      'offer_id': 'o-other',
      'location_id': 'loc-me',
      'qty': 1,
    });
  });

  test('отказ сервера понятен экрану', () async {
    rpc = (_) => throw const PostgrestException(
      message: 'offer_not_in_stock',
      code: 'P0001',
    );
    final result = await repo.takeOffer(
      offerId: 'o-other',
      locationId: 'loc-me',
      qty: 1,
    );
    expect(
      result,
      isA<Err<String, ChatFailure>>().having(
        (e) => e.failure,
        'failure',
        isA<FloorRejected>().having(
          (f) => f.reason,
          'reason',
          FloorRejection.notInStock,
        ),
      ),
    );
  });

  test(
    'без сети — офлайн, код группы приводится к верхнему регистру',
    () async {
      rpc = (_) => throw const SocketException('нет сети');
      final result = await repo.joinFloor(' ab12cd ');
      expect(calls.single.$2['p'], {'code': 'AB12CD'});
      expect(
        result,
        isA<Err<String, ChatFailure>>().having(
          (e) => e.failure,
          'failure',
          isA<ChatOffline>(),
        ),
      );
    },
  );
}
