import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/fines/data/powersync_fine_repository.dart';
import 'package:ordo/features/fines/domain/fine.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncFineRepository repository;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_fines_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    repository = PowerSyncFineRepository(
      db: db,
      currentUserId: () => 'owner',
      clock: () => DateTime.utc(2026, 12, 11, 10),
    );
    // Строки с сервера кладём мимо очереди отправки.
    Future<void> server(String table, String id, String json) => db.execute(
      'INSERT INTO ps_data__$table (id, data) VALUES (?, ?)',
      [id, json],
    );
    await server(
      'memberships',
      'm1',
      '{"org_id":"o1","user_id":"u1","role":"seller","is_active":1}',
    );
    await server('profiles', 'u1', '{"full_name":"Айбек"}');
    await server('sales', 's1', '{"org_id":"o1","seller_id":"u1"}');
    await server(
      'alerts',
      'a1',
      r'{"org_id":"o1","kind":"cash_mismatch","payload":"{\"closed_by\":\"u1\"}"}',
    );
    await server(
      'alerts',
      'a2',
      r'{"org_id":"o1","kind":"price_below_min","payload":"{\"sale_id\":\"s1\"}"}',
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  FineDraft draft({int som = 500, String? alertId}) => (FineDraft.create(
    orgId: 'o1',
    membershipId: 'm1',
    reason: FineReason.cashMismatch,
    amount: Money.major(som, Currency.kgs),
    alertId: alertId,
  ) as Ok<FineDraft, FineFailure>).value;

  Future<List<Fine>> month() =>
      repository.watchFines('o1', from: DateTime.utc(2026, 12)).first;

  test('виновника тревоги находим по смене и по чеку', () async {
    expect(await repository.suspectOf('a1'), 'm1');
    expect(await repository.suspectOf('a2'), 'm1');
    expect(await repository.suspectOf('нет такой'), isNull);
  });

  test('штраф и закрытие тревоги уходят одной транзакцией', () async {
    expect((await repository.issue(draft(alertId: 'a1'))).isOk, isTrue);

    final fine = (await month()).single;
    expect(fine.memberName, 'Айбек');
    expect(fine.amount, Money.major(500, Currency.kgs));
    final open = await db.getAll(
      'SELECT id FROM alerts WHERE resolved_at IS NULL',
    );
    expect([for (final row in open) row['id']], ['a2']);

    final transaction = await db.getNextCrudTransaction();
    expect([for (final e in transaction!.crud) e.table], ['fines', 'alerts']);
  });

  test('за одну тревогу дважды не штрафуем', () async {
    await repository.issue(draft(alertId: 'a1'));
    final again = await repository.issue(draft(alertId: 'a1'));
    expect(again, isA<Err<String, FineFailure>>());
    expect(await month(), hasLength(1));
  });

  test('отменённый остаётся в истории, но не в сумме', () async {
    final first = await repository.issue(draft());
    await repository.issue(draft(som: 200));
    await repository.cancel((first as Ok<String, FineFailure>).value);

    final fines = await month();
    expect(fines, hasLength(2));
    expect(Fine.total(fines), Money.major(200, Currency.kgs));
  });

  test('ноль и лишние нули не проходят', () {
    for (final som in [0, 100001]) {
      final result = FineDraft.create(
        orgId: 'o1',
        membershipId: 'm1',
        reason: FineReason.late,
        amount: Money.major(som, Currency.kgs),
      );
      expect(result, isA<Err<FineDraft, FineFailure>>(), reason: '$som');
    }
  });
}
