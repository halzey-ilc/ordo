import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/chat/data/powersync_chat_repository.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncChatRepository repo;
  var now = DateTime.utc(2026, 12, 11, 10);
  final calls = <(String, Map<String, Object?>)>[];
  Object? Function(String) rpcResult = (_) => null;

  Future<void> seed() async {
    await db.execute(
      'INSERT INTO chats (id, kind, title, created_at) VALUES '
      "('c1', 'direct', NULL, '2026-12-10T09:00:00.000000Z'), "
      "('c2', 'customer', 'Smart Point', '2026-12-10T08:00:00.000000Z')",
    );
    await db.execute(
      'INSERT INTO chat_members (id, chat_id, user_id, display_name, '
      'is_buyer, last_read_at) VALUES '
      "('m1', 'c1', 'me', 'Я', 0, NULL), "
      "('m2', 'c1', 'aibek', 'Айбек', 0, NULL), "
      "('m3', 'c2', 'me', 'Я', 0, '2026-12-11T09:00:00.000000Z'), "
      "('m4', 'c2', 'buyer', NULL, 1, NULL)",
    );
    // Время с сервера: ISO с микросекундами.
    await db.execute(
      'INSERT INTO chat_messages (id, chat_id, sender_id, body, created_at) '
      'VALUES '
      "('x1', 'c1', 'aibek', 'Привет', '2026-12-11T08:00:00.123456Z'), "
      "('x2', 'c2', 'buyer', 'Есть чёрный?', '2026-12-11T08:30:00.000000Z'), "
      "('x3', 'c2', 'buyer', 'Подойду', '2026-12-11T09:30:00.000000Z')",
    );
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_chat_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    now = DateTime.utc(2026, 12, 11, 10);
    calls.clear();
    rpcResult = (_) => null;
    repo = PowerSyncChatRepository(
      db: db,
      rpc: (function, params) async {
        calls.add((function, params));
        return rpcResult(function);
      },
      currentUserId: () => 'me',
      now: () => now,
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  test('время в формате сервера: строки сравниваются как время', () {
    expect(
      chatTimestamp(DateTime.utc(2026, 12, 11, 8, 5, 3, 7)),
      '2026-12-11T08:05:03.007000Z',
    );
  });

  test('список: свежие сверху, непрочитанное после отметки', () async {
    await seed();
    final chats = await repo.watchChats().first;
    expect(chats.map((c) => c.id), ['c2', 'c1']);
    final client = chats.first;
    expect(client.isClient, isTrue);
    expect(client.displayTitle, isNull, reason: 'имя покупателя скрыто');
    expect(client.unread, 1, reason: 'до 09:00 уже прочитано');
    expect(client.lastMessage, 'Подойду');
    final direct = chats.last;
    expect(direct.displayTitle, 'Айбек');
    expect(direct.unread, 1);
    expect(totalUnread(chats), 2);
    expect(chats.where(ChatFilter.team.accepts).single.id, 'c1');
  });

  test('отправка: сразу в переписке и документом в очередь', () async {
    await seed();
    await repo.send('c1', '  Через 5 минут  ');
    await repo.send('c1', '   ');
    final messages = await repo.watchMessages('c1').first;
    expect(messages.map((m) => m.body), ['Привет', 'Через 5 минут']);
    expect(messages.last.mine, isTrue);
    expect(messages.first.senderName, 'Айбек');

    final docs = await db.getAll('SELECT data FROM ps_crud ORDER BY id');
    final outbox = [
      for (final row in docs)
        jsonDecode(row['data']! as String) as Map<String, Object?>,
    ].where((d) => d['type'] == documentOutboxTable).toList();
    expect(outbox, hasLength(1));
    final payload = jsonDecode(
      (outbox.single['data']! as Map)['payload'] as String,
    ) as Map<String, Object?>;
    expect(payload['body'], 'Через 5 минут');
    expect(payload['chat_id'], 'c1');
  });

  test('прочитано до последнего сообщения, повтор ничего не шлёт', () async {
    await seed();
    await repo.markRead('c2');
    await repo.markRead('c2');
    final chat = await repo.watchChat('c2').first;
    expect(chat!.unread, 0);
    final reads = await db.getAll(
      "SELECT data FROM ps_crud WHERE data LIKE '%chat_read%'",
    );
    expect(reads, hasLength(1));
    expect(reads.single['data'], contains('2026-12-11T09:30:00.000000Z'));
  });

  test('ошибки сервера становятся понятными', () async {
    final repo = PowerSyncChatRepository(
      db: db,
      rpc: (function, params) async => switch (function) {
        'chat_create' => throw const PostgrestException(
          message: 'Можно добавить только коллег',
          code: '42501',
        ),
        _ => throw const SocketException('offline'),
      },
      currentUserId: () => 'me',
    );
    expect(
      (await repo.create(memberIds: ['x'])).failureOrNull,
      isA<ChatNotAllowed>(),
    );
    expect((await repo.openShopChat('org')).failureOrNull, isA<ChatOffline>());
  });

  test('группа уходит с названием, личный чат без', () async {
    rpcResult = (_) => 'new-chat';
    expect((await repo.create(memberIds: ['a'])).valueOrNull, 'new-chat');
    await repo.create(memberIds: ['a', 'b'], title: 'Продавцы');
    final direct = calls.first.$2['p']! as Map<String, Object?>;
    final group = calls.last.$2['p']! as Map<String, Object?>;
    expect(direct['kind'], 'direct');
    expect(direct.containsKey('title'), isFalse);
    expect(group['kind'], 'group');
    expect(group['title'], 'Продавцы');
  });
}
