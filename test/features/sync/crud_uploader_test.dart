import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sync/data/crud_uploader.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/sync/data/supabase_remote_writer.dart';
import 'package:powersync/powersync.dart';

/// Сервер в памяти: строки по `id`, как первичный ключ в Postgres.
class _FakeServer implements RemoteWriter {
  final tables = <String, Map<String, Map<String, Object?>>>{};
  final calls = <String>[];

  /// Ошибка, которую выбросит следующая подходящая операция.
  RemoteWriteException? Function(String table, String id)? failWhen;

  void _maybeFail(String table, String id) {
    final error = failWhen?.call(table, id);
    if (error != null) throw error;
  }

  @override
  Future<void> upsert(String table, Map<String, Object?> row) async {
    final id = row['id']! as String;
    calls.add('upsert $table/$id');
    _maybeFail(table, id);
    tables.putIfAbsent(table, () => {})[id] = {...row};
  }

  @override
  Future<void> update(
    String table,
    String id,
    Map<String, Object?> changes,
  ) async {
    calls.add('update $table/$id');
    _maybeFail(table, id);
    tables[table]?[id]?.addAll(changes);
  }

  @override
  Future<void> delete(String table, String id) async {
    calls.add('delete $table/$id');
    _maybeFail(table, id);
    tables[table]?.remove(id);
  }

  final documents = <(String, Map<String, Object?>)>[];

  @override
  Future<void> call(String function, Map<String, Object?> payload) async {
    final id = payload['id']! as String;
    calls.add('call $function/$id');
    _maybeFail(function, id);
    documents.add((function, payload));
  }
}

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late _FakeServer server;
  late CrudUploader uploader;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_upload_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    server = _FakeServer();
    uploader = CrudUploader(server, LocalRejectionStore(db));
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  /// Товар с вариантом одной транзакцией, как в каталоге.
  Future<void> addProductOffline() => db.writeTransaction((tx) async {
    await tx.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p1', 'org', 'Чехол', 'quantity')",
    );
    await tx.execute(
      'INSERT INTO product_variants (id, org_id, product_id, sale_price_minor) '
      "VALUES ('v1', 'org', 'p1', 90000)",
    );
  });

  /// То, что делает PowerSync: берёт транзакцию из очереди и отправляет.
  Future<void> uploadNext() async {
    final tx = await db.getNextCrudTransaction();
    if (tx != null) await uploader.upload(tx);
  }

  Future<int> queueSize() async =>
      (await db.get('SELECT count(*) AS n FROM ps_crud'))['n'] as int;

  test('офлайн-изменение уходит на сервер с id устройства', () async {
    await addProductOffline();
    expect(await queueSize(), 2);

    await uploadNext();

    expect(server.tables['products'], {
      'p1': {
        'id': 'p1',
        'org_id': 'org',
        'name': 'Чехол',
        'tracking': 'quantity',
      },
    });
    expect(server.tables['product_variants']!.keys, ['v1']);
    expect(await queueSize(), 0);
  });

  test('обрыв связи посреди транзакции: повтор без дублей', () async {
    await addProductOffline();
    // Товар записан, на варианте пропала сеть.
    server.failWhen = (table, _) => table == 'product_variants'
        ? const RemoteWriteException(message: 'SocketException')
        : null;

    await expectLater(uploadNext(), throwsA(isA<RemoteWriteException>()));
    expect(await queueSize(), 2, reason: 'транзакция осталась в очереди');

    server.failWhen = null;
    await uploadNext();

    expect(server.calls, [
      'upsert products/p1',
      'upsert product_variants/v1',
      'upsert products/p1',
      'upsert product_variants/v1',
    ]);
    expect(server.tables['products'], hasLength(1));
    expect(server.tables['product_variants'], hasLength(1));
    expect(await queueSize(), 0);
  });

  test('ошибка сервера 5xx не отбрасывает данные', () async {
    await addProductOffline();
    server.failWhen = (_, _) =>
        const RemoteWriteException(code: 'PGRST000', message: 'unavailable');

    await expectLater(uploadNext(), throwsA(isA<RemoteWriteException>()));

    expect(await queueSize(), 2);
    expect(await db.getAll('SELECT * FROM $uploadRejectionsTable'), isEmpty);
  });

  test('отказ RLS не блокирует очередь и сохраняется локально', () async {
    await addProductOffline();
    server.failWhen = (table, _) => table == 'products'
        ? const RemoteWriteException(code: '42501', message: 'RLS')
        : null;

    await uploadNext();

    expect(await queueSize(), 0);
    expect(server.tables['product_variants']!.keys, ['v1']);
    final rejected = await db.getAll(
      'SELECT table_name, op, row_id, error_code FROM $uploadRejectionsTable',
    );
    expect(rejected, [
      {
        'table_name': 'products',
        'op': 'PUT',
        'row_id': 'p1',
        'error_code': '42501',
      },
    ]);
  });

  test('изменение и удаление отправляются по id', () async {
    await addProductOffline();
    await uploadNext();

    await db.execute(
      "UPDATE products SET name = 'Чехол MagSafe' WHERE id = 'p1'",
    );
    await db.execute("DELETE FROM product_variants WHERE id = 'v1'");
    await uploadNext();
    await uploadNext();

    expect(server.calls.skip(2), [
      'update products/p1',
      'delete product_variants/v1',
    ]);
    expect(server.tables['products']!['p1']!['name'], 'Чехол MagSafe');
  });

  test('документ уходит одним вызовом, локальные строки рядом — нет', () async {
    await db.writeTransaction((tx) async {
      await tx.execute(
        'INSERT INTO stock_balances (id, location_id, variant_id, qty) '
        "VALUES ('b1', 'l1', 'v1', 5)",
      );
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
        ['r1', 'receipt', '{"id": "r1", "lines": []}'],
      );
    });

    await uploadNext();

    expect(server.calls, ['call post_receipt/r1']);
    expect(server.documents.single.$2, {'id': 'r1', 'lines': <Object?>[]});
    expect(await db.getNextCrudTransaction(), isNull);
  });

  test('jsonb уходит объектом', () {
    expect(
      CrudUploader.decodeJsonColumns({'attributes': '{"a":1}', 'name': '{x}'}),
      {
        'attributes': {'a': 1},
        'name': '{x}',
      },
    );
  });

  test('коды ошибок: окончательные и временные', () {
    bool permanent(String? code) =>
        RemoteWriteException(code: code, message: '').isPermanent;

    expect(permanent('23505'), isTrue, reason: 'уникальность');
    expect(permanent('23503'), isTrue, reason: 'внешний ключ');
    expect(permanent('22003'), isTrue, reason: 'выход за диапазон');
    expect(permanent('42501'), isTrue, reason: 'RLS');
    expect(permanent('P0001'), isTrue, reason: 'триггер');
    expect(permanent(null), isFalse, reason: 'сеть');
    expect(permanent('PGRST301'), isFalse, reason: 'истёк токен');
    expect(permanent('57014'), isFalse, reason: 'таймаут запроса');
  });
}
