import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:ordo/features/sync/data/error_reporter.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late List<List<Map<String, Object?>>> sent;
  late bool online;
  late bool failing;
  var ids = 0;

  ErrorReporter reporter() => ErrorReporter(
    db: db,
    send: (batch) async {
      if (failing) throw const SocketException('нет сети');
      sent.add(batch);
    },
    canSend: () => online,
    newId: () => 'e${++ids}',
  );

  LogRecord severe(String message, [Object? error]) =>
      LogRecord(Level.SEVERE, message, 'cashier', error, StackTrace.current);

  Future<int> waiting() async =>
      (await db.get('SELECT count(*) AS n FROM $errorReportsTable'))['n']!
          as int;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_errors_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    sent = [];
    online = true;
    failing = false;
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('ошибка уходит на сервер с id и версией, очередь пустеет', () async {
    await reporter().record(severe('Касса упала', StateError('пусто')));

    final row = sent.single.single;
    expect(row['id'], 'e1');
    expect(row['logger'], 'cashier');
    expect(row['message'], 'Касса упала');
    expect(row['error'], contains('пусто'));
    expect(row['stack'], isNotNull);
    expect(await waiting(), 0);
  });

  test('без входа или сети ошибки ждут на телефоне, потом уходят', () async {
    online = false;
    final r = reporter();
    await r.record(severe('первая'));
    online = true;
    failing = true;
    await r.record(severe('вторая'));
    expect(sent, isEmpty);
    expect(await waiting(), 2);

    failing = false;
    await r.flush();
    expect(sent.single.map((e) => e['message']), ['первая', 'вторая']);
    expect(await waiting(), 0);
  });

  test('одна и та же ошибка за запуск — одна запись', () async {
    online = false;
    final r = reporter();
    for (var i = 0; i < 100; i++) {
      await r.record(severe('ошибка в сборке экрана'));
    }
    expect(await waiting(), 1);
  });

  test('за запуск не больше perLaunch разных ошибок', () async {
    online = false;
    final r = reporter();
    for (var i = 0; i < ErrorReporter.perLaunch + 10; i++) {
      await r.record(severe('ошибка $i'));
    }
    expect(await waiting(), ErrorReporter.perLaunch);
  });

  test('слушает журнал: SEVERE уходит, предупреждения — нет', () async {
    final r = reporter()..start();
    addTearDown(r.dispose);
    Logger.root.level = Level.ALL;
    Logger('stock').warning('не страшно');
    Logger('stock').severe('страшно');
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(sent.expand((b) => b).map((e) => e['message']), ['страшно']);
  });
}
