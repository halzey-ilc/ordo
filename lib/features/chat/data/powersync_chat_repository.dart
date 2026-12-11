import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _log = Logger('chat');

/// Вызов серверной функции; в тестах подменяется.
typedef ChatRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// Время в том же виде, что отдаёт сервер: ISO, `T`, шесть знаков дробной
/// части, `Z`. Тогда строки сравниваются в SQL как время.
String chatTimestamp(DateTime time) {
  final utc = time.toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  final micros = (utc.millisecond * 1000 + utc.microsecond).toString().padLeft(
    6,
    '0',
  );
  return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-'
      '${two(utc.day)}T${two(utc.hour)}:${two(utc.minute)}:'
      '${two(utc.second)}.${micros}Z';
}

DateTime? _time(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Чаты из локальной базы PowerSync.
final class PowerSyncChatRepository implements ChatRepository {
  new({
    required this._db,
    required this._rpc,
    required this._currentUserId,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final PowerSyncDatabase _db;
  final ChatRpc _rpc;
  final String? Function() _currentUserId;
  final DateTime Function() _now;

  // Последнее сообщение берём из локальных строк, а не из chats.last_message:
  // своё сообщение видно в списке сразу, до ответа сервера.
  static const _summarySql = '''
    SELECT c.id, c.kind, c.title, c.created_at, c.invite_code, me.is_buyer,
      (SELECT group_concat(COALESCE(o.display_name, ''), char(31))
         FROM chat_members o
         WHERE o.chat_id = c.id AND o.user_id <> me.user_id) AS others,
      (SELECT count(*) FROM chat_members o
         WHERE o.chat_id = c.id AND o.user_id <> me.user_id) AS others_count,
      (SELECT count(*) FROM chat_messages x
         WHERE x.chat_id = c.id AND x.sender_id <> me.user_id
           AND (me.last_read_at IS NULL OR x.created_at > me.last_read_at))
        AS unread,
      last.body AS last_body, last.created_at AS last_at,
      last.sender_id AS last_sender
    FROM chats c
    JOIN chat_members me ON me.chat_id = c.id AND me.user_id = ?
    LEFT JOIN chat_messages last ON last.id = (
      SELECT x.id FROM chat_messages x WHERE x.chat_id = c.id
      ORDER BY x.created_at DESC LIMIT 1)
  ''';

  ChatSummary _summary(Map<String, Object?> row, String me) {
    final count = (row['others_count'] as num?)?.toInt() ?? 0;
    final names = (row['others'] as String?)?.split('\u001f') ?? const [];
    return ChatSummary(
      id: row['id']! as String,
      kind: ChatKind.fromCode(row['kind'] as String?),
      title: row['title'] as String?,
      otherNames: [
        for (var i = 0; i < count; i++)
          switch (i < names.length ? names[i] : '') {
            '' => null,
            final name => name,
          },
      ],
      unread: (row['unread'] as num?)?.toInt() ?? 0,
      iAmBuyer: row['is_buyer'] == 1,
      lastMessage: row['last_body'] as String?,
      lastMessageAt: _time(row['last_at']),
      lastFromMe: row['last_sender'] == me,
      createdAt: _time(row['created_at']),
      inviteCode: row['invite_code'] as String?,
    );
  }

  @override
  Stream<List<ChatSummary>> watchChats() {
    final me = _currentUserId();
    if (me == null) return Stream.value(const []);
    return _db
        .watch(
          '$_summarySql ORDER BY COALESCE(last.created_at, c.created_at) DESC',
          parameters: [me],
        )
        .map((rows) => [for (final row in rows) _summary(row, me)]);
  }

  @override
  Stream<ChatSummary?> watchChat(String chatId) {
    final me = _currentUserId();
    if (me == null) return Stream.value(null);
    return _db
        .watch('$_summarySql WHERE c.id = ?', parameters: [me, chatId])
        .map((rows) => rows.isEmpty ? null : _summary(rows.first, me));
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId) {
    final me = _currentUserId();
    return _db
        .watch(
          '''
          SELECT x.id, x.chat_id, x.sender_id, x.body, x.created_at,
                 x.kind, x.ref_id, m.display_name, m.is_buyer
          FROM chat_messages x
          LEFT JOIN chat_members m
            ON m.chat_id = x.chat_id AND m.user_id = x.sender_id
          WHERE x.chat_id = ?
          ORDER BY x.created_at
          ''',
          parameters: [chatId],
        )
        .map(
          (rows) => [
            for (final row in rows)
              ChatMessage(
                id: row['id']! as String,
                chatId: row['chat_id']! as String,
                senderId: row['sender_id']! as String,
                body: row['body'] as String? ?? '',
                createdAt: _time(row['created_at']) ?? _now(),
                mine: row['sender_id'] == me,
                senderName: row['display_name'] as String?,
                fromBuyer: row['is_buyer'] == 1,
                kind: MessageKind.fromCode(row['kind'] as String?),
                refId: row['ref_id'] as String?,
              ),
          ],
        );
  }

  @override
  Future<void> send(String chatId, String body) async {
    final text = body.trim();
    final me = _currentUserId();
    if (text.isEmpty || me == null) return;
    final id = uuid.v4();
    await _db.writeTransaction((tx) async {
      // Локальная строка — для мгновенного экрана; на сервер уходит только
      // документ, сервер запишет сообщение сам.
      await tx.execute(
        'INSERT INTO chat_messages (id, chat_id, sender_id, body, created_at) '
        'VALUES (?, ?, ?, ?, ?)',
        [id, chatId, me, text, chatTimestamp(_now())],
      );
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
        [
          id,
          'chat_message',
          jsonEncode({'id': id, 'chat_id': chatId, 'body': text}),
        ],
      );
    });
  }

  @override
  Future<void> markRead(String chatId) async {
    final me = _currentUserId();
    if (me == null) return;
    // Прочитано до последнего сообщения в чате, а не до часов телефона:
    // часы могут спешить.
    final row = await _db.getOptional(
      '''
      SELECT max(x.created_at) AS last_at, m.last_read_at
      FROM chat_members m
      LEFT JOIN chat_messages x
        ON x.chat_id = m.chat_id AND x.sender_id <> m.user_id
      WHERE m.chat_id = ? AND m.user_id = ?
      ''',
      [chatId, me],
    );
    final lastAt = row?['last_at'] as String?;
    final readAt = row?['last_read_at'] as String?;
    if (lastAt == null || (readAt != null && readAt.compareTo(lastAt) >= 0)) {
      return;
    }
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE chat_members SET last_read_at = ? '
        'WHERE chat_id = ? AND user_id = ?',
        [lastAt, chatId, me],
      );
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
        [
          uuid.v4(),
          'chat_read',
          jsonEncode({'chat_id': chatId, 'read_at': lastAt}),
        ],
      );
    });
  }

  @override
  Future<Result<List<ChatContact>, ChatFailure>> contacts() => _call(
    'chat_contacts',
    const {},
    (data) => [
      for (final row in data as List<Object?>? ?? const [])
        if (row case final Map<String, Object?> r)
          ChatContact(
            userId: r['user_id']! as String,
            name: r['full_name'] as String?,
            role: r['role'] as String? ?? 'seller',
            orgName: r['org_name'] as String? ?? '',
          ),
    ],
  );

  @override
  Future<Result<String, ChatFailure>> create({
    required List<String> memberIds,
    String? title,
  }) => _call('chat_create', {
    'p': {
      'id': uuid.v4(),
      'kind': title == null ? 'direct' : 'group',
      'title': ?title,
      'member_ids': memberIds,
    },
  }, (data) => data! as String);

  @override
  Future<Result<String, ChatFailure>> openShopChat(
    String orgId, {
    String? orderId,
  }) => _call('chat_open_shop', {
    'p': {'org_id': orgId, 'order_id': ?orderId},
  }, (data) => data! as String);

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
        _ => ChatInvalid(e.message),
      });
    } on Exception catch (e) {
      _log.info('$function: нет связи', e);
      return const Err(ChatOffline());
    }
  }
}
