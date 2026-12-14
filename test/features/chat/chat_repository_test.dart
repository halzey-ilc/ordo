import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/chat/data/chat_rows.dart';
import 'package:ordo/features/chat/data/powersync_chat_repository.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/voice_recorder_bar.dart';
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
    expect(chats.where(ChatFilter.direct.accepts).single.id, 'c1');
  });

  test('отправка: сразу в переписке и документом в очередь', () async {
    await seed();
    await repo.send('c1', '  Через 5 минут  ');
    await repo.send('c1', '   ');
    final messages = await repo.watchMessages('c1', limit: 50).first;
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

  test('ответ, карточка и фото: снимок в строке и в документе', () async {
    await seed();
    await repo.send('c1', 'Беру', replyTo: 'x1');
    now = now.add(const Duration(seconds: 1));
    await repo.sendItem(
      'c1',
      const ChatItem(title: 'iPhone 15', price: Money(7490000, Currency.kgs)),
    );
    now = now.add(const Duration(seconds: 1));
    await repo.sendFile(
      'c1',
      MessageKind.photo,
      const ChatFile(path: 'c1/p.jpg'),
      caption: ' Вот он ',
    );
    final [_, reply, item, photo] = await repo
        .watchMessages('c1', limit: 50)
        .first;
    expect(reply.quote?.body, 'Привет');
    expect(reply.quote?.senderName, 'Айбек');
    expect(reply.pending, isTrue, reason: 'документ ещё в очереди');
    expect(item.item?.price, const Money(7490000, Currency.kgs));
    expect(photo.file?.path, 'c1/p.jpg');
    expect(photo.caption, 'Вот он');
    final docs = await db.getAll(
      "SELECT data FROM ps_crud WHERE data LIKE '%chat_message%' "
      "AND data LIKE '%payload%' ORDER BY id",
    );
    final last = jsonDecode(docs.last['data']! as String) as Map;
    final payload =
        jsonDecode((last['data'] as Map)['payload'] as String) as Map;
    expect(payload['kind'], 'photo');
    expect((payload['meta'] as Map)['path'], 'c1/p.jpg');
  });

  test('инкогнито: сообщение знает срок, текст уходит из списка', () async {
    await seed();
    await db.execute("UPDATE chats SET ttl_seconds = 3600 WHERE id = 'c1'");
    await repo.send('c1', 'Секрет');
    final sent = (await repo.watchMessages('c1', limit: 50).first).last;
    expect(sent.expired(now), isFalse);
    expect(sent.expired(now.add(const Duration(hours: 2))), isTrue);
    now = now.add(const Duration(hours: 2));
    final chat = await repo.watchChat('c1').first;
    expect(chat!.lastMessage, isNull);
    expect(ChatFilter.incognito.accepts(chat), isTrue);
    expect(ChatFilter.direct.accepts(chat), isFalse);
  });

  test('галочка «прочитано» — когда прочитал собеседник', () async {
    await seed();
    await db.execute(
      "UPDATE chat_members SET last_read_at = '2026-12-11T10:30:00.000000Z' "
      "WHERE id = 'm2'",
    );
    final chat = await repo.watchChat('c1').first;
    expect(chat!.readAt(DateTime.utc(2026, 12, 11, 10)), isTrue);
    expect(chat.readAt(DateTime.utc(2026, 12, 11, 11)), isFalse);
    expect(chat.otherUserId, 'aibek');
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

  test('голосовое хранит длительность и громкость', () async {
    await seed();
    await repo.sendFile(
      'c1',
      MessageKind.voice,
      const ChatFile(
        path: 'c1/v.m4a',
        duration: Duration(seconds: 7),
        wave: [10, 90],
      ),
    );
    final voice = (await repo.watchMessages('c1', limit: 50).first).last;
    expect(voice.kind, MessageKind.voice);
    expect(voice.file?.duration, const Duration(seconds: 7));
    expect(voice.file?.wave, [10, 90]);
    expect(voice.body, 'Голосовое сообщение');
  });

  test('скрытый чат возвращается с новым сообщением', () async {
    await seed();
    now = DateTime.utc(2026, 12, 11, 23);
    await repo.hide('c1');
    expect((await repo.watchChat('c1').first)!.isHidden, isTrue);
    now = now.add(const Duration(minutes: 1));
    await repo.send('c1', 'Я тут');
    expect((await repo.watchChat('c1').first)!.isHidden, isFalse);
  });

  Future<List<(String, Map<String, Object?>)>> outbox() async {
    final rows = await db.getAll('SELECT data FROM ps_crud ORDER BY id');
    return [
      for (final row in rows)
        if (jsonDecode(row['data']! as String) case {
          'type': documentOutboxTable,
          'data': {'kind': final String kind, 'payload': final String payload},
        })
          (kind, jsonDecode(payload) as Map<String, Object?>),
    ];
  }

  Future<ChatMessage> first(String chat) async =>
      (await repo.watchMessages(chat, limit: 50).first).first;

  test('отметка одна на человека: меняется и снимается', () async {
    await seed();
    await db.execute(
      'INSERT INTO chat_reactions (id, chat_id, message_id, user_id, code) '
      "VALUES ('r1', 'c1', 'x1', 'aibek', 'heart')",
    );
    await repo.react(await first('c1'), ChatReaction.heart);
    var m = await first('c1');
    expect(m.reactions, {ChatReaction.heart: 2});
    expect(m.myReaction, ChatReaction.heart);

    await repo.react(m, ChatReaction.done);
    m = await first('c1');
    expect(m.reactions, {ChatReaction.heart: 1, ChatReaction.done: 1});

    await repo.react(m, null);
    m = await first('c1');
    expect(m.reactions, {ChatReaction.heart: 1});
    expect(m.myReaction, isNull);
    expect((await outbox()).map((d) => d.$1).toSet(), {'chat_react'});
  });

  test('правка и удаление видны сразу, уходят документами', () async {
    await seed();
    await repo.send('c1', 'Ставим 97');
    final id = (await repo.watchMessages('c1', limit: 50).first).last.id;
    await repo.edit(id, ' Ставим 98 ');
    var m = (await repo.watchMessages('c1', limit: 50).first).last;
    expect(m.body, 'Ставим 98');
    expect(m.edited, isTrue);
    await repo.delete(id);
    m = (await repo.watchMessages('c1', limit: 50).first).last;
    expect(m.deleted, isTrue);
    expect(m.body, isNot(contains('98')));
    expect(
      (await outbox()).map((d) => d.$1),
      containsAllInOrder(['chat_message_edit', 'chat_message_delete']),
    );
  });

  test('закреплённый чат выше свежего, без звука не считается', () async {
    await seed();
    await repo.setPinned('c1', value: true);
    await repo.setMuted('c2', value: true);
    final chats = await repo.watchChats().first;
    expect(chats.map((c) => c.id), ['c1', 'c2']);
    expect(chats.last.muted, isTrue);
    expect(totalUnread(chats), 1);
    await repo.setPinned('c1', value: false);
    expect((await repo.watchChats().first).first.id, 'c2');
  });

  test('позвали меня — чат без звука всё равно считается', () async {
    await seed();
    await repo.setMuted('c1', value: true);
    await db.execute(
      'INSERT INTO chat_messages (id, chat_id, sender_id, body, created_at, '
      "meta) VALUES ('x9', 'c1', 'aibek', '@Я глянь', "
      "'2026-12-11T09:00:00.000000Z', ?)",
      [
        jsonEncode({
          'mentions': [
            {'id': 'me', 'name': 'Я'},
          ],
        }),
      ],
    );
    final chat = (await repo.watchChat('c1').first)!;
    expect(chat.mentioned, isTrue);
    expect(totalUnread([chat]), 2);
  });

  test('переписка частями, поиск и глубина сообщения', () async {
    await seed();
    final last = await repo.watchMessages('c2', limit: 1).first;
    expect(last.map((m) => m.id), ['x3']);
    expect(await repo.depthOf('c2', 'x2'), 2);
    expect(await repo.depthOf('c2', 'нет'), 0);
    // Регистр кириллицы SQLite сам не понимает.
    expect(await repo.search('c2', 'ЧЁРНЫЙ есть'), ['x2']);
    expect(await repo.search('c2', '100%'), isEmpty);
  });

  test('громкость сжимается в столбики', () {
    expect(waveBars([]), isEmpty);
    final bars = waveBars([for (var i = 0; i < 100; i++) i / 100], bars: 4);
    expect(bars, [24, 49, 74, 99]);
    expect(waveBars([0, 1]), hasLength(32));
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
