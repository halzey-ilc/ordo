import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/features/sync/data/powersync_sign_out_service.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockAuth extends Mock implements GoTrueClient;

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late _MockAuth auth;

  setUpAll(() => registerFallbackValue(SignOutScope.local));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_signout_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    auth = _MockAuth();
    when(() => auth.signOut(scope: any(named: 'scope')))
        .thenAnswer((_) async {});
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('с неотправленной продажей выйти нельзя, данные целы', () async {
    await db.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p1', 'org', 'Чехол', 'quantity')",
    );

    final result = await PowerSyncSignOutService(db, auth).signOut();

    expect(result.failureOrNull!.pendingUploads, 1);
    verifyNever(() => auth.signOut(scope: any(named: 'scope')));
    expect(await db.getAll('SELECT * FROM products'), hasLength(1));
  });

  test('всё отправлено — выход стирает локальную базу', () async {
    await db.execute(
      'INSERT INTO products (id, org_id, name, tracking) '
      "VALUES ('p1', 'org', 'Чехол', 'quantity')",
    );
    await (await db.getNextCrudTransaction())!.complete();

    final result = await PowerSyncSignOutService(db, auth).signOut();

    expect(result.isOk, isTrue);
    verify(() => auth.signOut()).called(1);
    expect(await db.getAll('SELECT * FROM products'), isEmpty);
  });
}
