import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:ordo/features/telegram/data/telegram_repository_impl.dart';
import 'package:ordo/features/telegram/domain/telegram.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late Object? Function(String, Map<String, Object?>) server;
  final calls = <(String, Map<String, Object?>)>[];

  AppTelegramRepository repo() => AppTelegramRepository(
    db: db,
    rpc: (f, p) async {
      calls.add((f, p));
      return server(f, p);
    },
    currentUserId: () => 'u1',
  );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_tg_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/t.db');
    await db.initialize();
    calls.clear();
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('ссылка на бота от сервера', () async {
    server = (_, _) => 'https://t.me/ordo_bot?start=abc';
    final result = await repo().link('o1');
    expect(result.valueOrNull, Uri.parse('https://t.me/ordo_bot?start=abc'));
    expect(calls.single.$1, 'telegram_link');
    expect(calls.single.$2, {'p_org': 'o1'});
  });

  test('ошибки сервера понятны человеку', () async {
    server = (_, _) => throw const PostgrestException(
      message: 'telegram_not_configured',
      code: 'P0001',
    );
    expect(
      (await repo().link('o1')).failureOrNull,
      isA<TelegramNotConfigured>(),
    );
    server = (_, _) =>
        throw const PostgrestException(message: 'owner only', code: '42501');
    expect((await repo().link('o1')).failureOrNull, isA<TelegramNotAllowed>());
    server = (_, _) => throw const SocketException('нет сети');
    expect((await repo().unlink('o1')).failureOrNull, isA<TelegramOffline>());
  });

  test('статус: подключён, когда синхронизация принесла чат', () async {
    expect(await repo().watchConnected('o1').first, isFalse);
    await db.execute(
      'INSERT INTO notification_settings '
      '(id, org_id, user_id, telegram_chat_id) '
      "VALUES ('n1', 'o1', 'u1', '777')",
    );
    expect(await repo().watchConnected('o1').first, isTrue);
    expect(await repo().watchConnected('o2').first, isFalse);
  });

  test('отключение уходит на сервер', () async {
    server = (_, _) => null;
    expect((await repo().unlink('o1')).isOk, isTrue);
    expect(calls.single.$1, 'telegram_unlink');
  });
}
