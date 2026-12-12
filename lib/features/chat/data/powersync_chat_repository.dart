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
    SELECT c.id, c.kind, c.title, c.created_at, c.invite_code, c.org_id,
      c.order_id, c.ttl_seconds, c.photo_path, me.is_buyer,
      c.created_by = me.user_id AS mine_group,
      me.hidden_at,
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
      last.sender_id AS last_sender, last.kind AS last_kind,
      last.expires_at AS last_expires,
      (SELECT o.display_name FROM chat_members o
         WHERE o.chat_id = c.id AND o.user_id = last.sender_id)
        AS last_sender_name,
      (SELECT max(o.last_read_at) FROM chat_members o
         WHERE o.chat_id = c.id AND o.user_id <> me.user_id) AS read_at,
      CASE WHEN c.kind = 'direct' THEN
        (SELECT p.phone FROM chat_members o JOIN profiles p ON p.id = o.user_id
           WHERE o.chat_id = c.id AND o.user_id <> me.user_id LIMIT 1)
      END AS other_phone,
      CASE WHEN c.kind = 'direct' OR (c.kind = 'customer' AND NOT me.is_buyer)
      THEN
        (SELECT o.user_id FROM chat_members o
           WHERE o.chat_id = c.id AND o.user_id <> me.user_id
           ORDER BY o.is_buyer DESC LIMIT 1)
      END AS other_user,
      CASE WHEN c.kind IN ('direct', 'customer') THEN
        (SELECT o.avatar_path FROM chat_members o
           WHERE o.chat_id = c.id AND o.user_id <> me.user_id
           ORDER BY o.is_buyer DESC LIMIT 1)
      END AS other_avatar,
      (SELECT o.display_name FROM chat_members o
         WHERE o.chat_id = c.id AND o.is_buyer = 1 LIMIT 1) AS buyer_name
    FROM chats c
    JOIN chat_members me ON me.chat_id = c.id AND me.user_id = ?
    LEFT JOIN chat_messages last ON last.id = (
      SELECT x.id FROM chat_messages x WHERE x.chat_id = c.id
      ORDER BY x.created_at DESC LIMIT 1)
  ''';

  ChatSummary _summary(Map<String, Object?> row, String me) {
    final count = (row['others_count'] as num?)?.toInt() ?? 0;
    final names = (row['others'] as String?)?.split('\u001f') ?? const [];
    final ttl = (row['ttl_seconds'] as num?)?.toInt();
    // Истёкшее сообщение сервер удалит сам, но до синхронизации его текст
    // не должен висеть в списке.
    final expires = _time(row['last_expires']);
    final gone = expires != null && !expires.isAfter(_now());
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
      lastMessage: gone ? null : row['last_body'] as String?,
      lastMessageAt: _time(row['last_at']),
      lastFromMe: row['last_sender'] == me,
      createdAt: _time(row['created_at']),
      inviteCode: row['invite_code'] as String?,
      orgId: row['org_id'] as String?,
      orderId: row['order_id'] as String?,
      ttl: ttl == null ? null : Duration(seconds: ttl),
      lastSenderName: row['last_sender_name'] as String?,
      lastKind: MessageKind.fromCode(row['last_kind'] as String?),
      readByOthersAt: _time(row['read_at']),
      otherPhone: row['other_phone'] as String?,
      otherUserId: row['other_user'] as String?,
      hiddenAt: _time(row['hidden_at']),
      // Покупатель видит магазин, а не продавцов поимённо.
      photoPath: row['is_buyer'] == 1
          ? null
          : (row['photo_path'] ?? row['other_avatar']) as String?,
      buyerName: row['buyer_name'] as String?,
      mineGroup: row['mine_group'] == 1,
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
          r'''
          SELECT x.id, x.chat_id, x.sender_id, x.body, x.created_at,
                 x.kind, x.ref_id, x.meta, x.expires_at,
                 m.display_name, m.is_buyer, m.avatar_path,
                 q.body AS quote_body, q.sender_id AS quote_sender,
                 qm.display_name AS quote_name,
                 EXISTS (SELECT 1 FROM ps_crud c
                   WHERE c.data ->> '$.id' = x.id) AS pending
          FROM chat_messages x
          LEFT JOIN chat_members m
            ON m.chat_id = x.chat_id AND m.user_id = x.sender_id
          LEFT JOIN chat_messages q ON q.id = x.reply_to
          LEFT JOIN chat_members qm
            ON qm.chat_id = q.chat_id AND qm.user_id = q.sender_id
          WHERE x.chat_id = ?
          ORDER BY x.created_at
          ''',
          parameters: [chatId],
          // Галочка «отправлено» меняется, когда документ ушёл из очереди.
          triggerOnTables: const ['chat_messages', 'chat_members', 'ps_crud'],
        )
        .map((rows) => [for (final row in rows) _message(row, me)]);
  }

  ChatMessage _message(Map<String, Object?> row, String? me) {
    final meta = switch (row['meta']) {
      final String raw => jsonDecode(raw),
      _ => null,
    };
    final data = meta is Map<String, Object?>
        ? meta
        : const <String, Object?>{};
    final kind = MessageKind.fromCode(row['kind'] as String?);
    final quote = row['quote_body'] as String?;
    return ChatMessage(
      id: row['id']! as String,
      chatId: row['chat_id']! as String,
      senderId: row['sender_id']! as String,
      body: row['body'] as String? ?? '',
      createdAt: _time(row['created_at']) ?? _now(),
      mine: row['sender_id'] == me,
      senderName: row['display_name'] as String?,
      fromBuyer: row['is_buyer'] == 1,
      senderAvatar: row['avatar_path'] as String?,
      kind: kind,
      refId: row['ref_id'] as String?,
      quote: quote == null
          ? null
          : ChatQuote(
              body: quote,
              mine: row['quote_sender'] == me,
              senderName: row['quote_name'] as String?,
            ),
      item: kind == MessageKind.item || kind == MessageKind.invoice
          ? ChatItem.fromMeta(data)
          : null,
      file: ChatFile.fromMeta(data),
      passport: kind == MessageKind.passport
          ? ChatPassport.fromMeta(data)
          : null,
      caption: data['caption'] as String?,
      expiresAt: _time(row['expires_at']),
      pending: row['pending'] == 1,
    );
  }

  @override
  Future<void> send(String chatId, String body, {String? replyTo}) =>
      _post(chatId, body, replyTo: replyTo);

  // Текст карточки — для превью в списке и для старой версии приложения.
  @override
  Future<void> sendItem(String chatId, ChatItem item) => _post(
    chatId,
    '${item.title}\n${item.price.format()}',
    kind: MessageKind.item,
    meta: item.toMeta(),
  );

  @override
  Future<void> sendInvoice(String chatId, ChatItem invoice) => _post(
    chatId,
    'Счёт: ${invoice.title}\n${invoice.price.format()}',
    kind: MessageKind.invoice,
    meta: invoice.toMeta(),
  );

  @override
  Future<void> sendPassport(String chatId, ChatPassport passport) => _post(
    chatId,
    ['Паспорт: ${passport.title}', ...passport.lines].join('\n'),
    kind: MessageKind.passport,
    meta: passport.toMeta(),
  );

  @override
  Future<Map<String, Set<String>>> incognitoFiles() async {
    final rows = await _db.getAll(
      'SELECT c.id AS chat, m.meta AS meta, m.expires_at AS expires '
      'FROM chats c LEFT JOIN chat_messages m ON m.chat_id = c.id '
      'WHERE c.ttl_seconds IS NOT NULL',
    );
    final files = <String, Set<String>>{};
    for (final row in rows) {
      final live = files.putIfAbsent(row['chat']! as String, () => {});
      final expires = _time(row['expires']);
      if (expires == null || !expires.isAfter(_now())) continue;
      final meta = row['meta'];
      if (meta is! String) continue;
      if (jsonDecode(meta) case {'path': final String path}) live.add(path);
    }
    return files;
  }

  @override
  Future<void> sendFile(
    String chatId,
    MessageKind kind,
    ChatFile file, {
    String? caption,
  }) {
    final text = caption?.trim() ?? '';
    return _post(
      chatId,
      text.isNotEmpty
          ? text
          : switch (kind) {
              MessageKind.voice => 'Голосовое сообщение',
              MessageKind.video => 'Видео',
              MessageKind.file => file.name ?? 'Файл',
              _ => 'Фото',
            },
      kind: kind,
      meta: {...file.toMeta(), if (text.isNotEmpty) 'caption': text},
    );
  }

  @override
  Future<void> hide(String chatId) async {
    final me = _currentUserId();
    if (me == null) return;
    final at = chatTimestamp(_now());
    await _db.writeTransaction((tx) async {
      await tx.execute(
        'UPDATE chat_members SET hidden_at = ? '
        'WHERE chat_id = ? AND user_id = ?',
        [at, chatId, me],
      );
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
        [
          uuid.v4(),
          'chat_hide',
          jsonEncode({'chat_id': chatId, 'at': at}),
        ],
      );
    });
  }

  @override
  Future<Map<String, DateTime>> presence(List<String> userIds) async {
    final result = await _call(
      'chat_presence',
      {'p_users': userIds},
      (data) => {
        for (final row in data as List<Object?>? ?? const [])
          if (row case {'user_id': final String id, 'seen_at': final String at})
            id: ?_time(at),
      },
    );
    return result.valueOrNull ?? const {};
  }

  Future<void> _post(
    String chatId,
    String body, {
    MessageKind kind = MessageKind.text,
    String? replyTo,
    Map<String, Object?>? meta,
  }) async {
    final text = body.trim();
    final me = _currentUserId();
    if (text.isEmpty || me == null) return;
    final id = uuid.v4();
    final now = _now();
    await _db.writeTransaction((tx) async {
      final chat = await tx.getOptional(
        'SELECT ttl_seconds FROM chats WHERE id = ?',
        [chatId],
      );
      final ttl = (chat?['ttl_seconds'] as num?)?.toInt();
      // Локальная строка — для мгновенного экрана; на сервер уходит только
      // документ, сервер запишет сообщение сам.
      await tx.execute(
        'INSERT INTO chat_messages (id, chat_id, sender_id, body, created_at, '
        'kind, reply_to, meta, expires_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [
          id,
          chatId,
          me,
          text,
          chatTimestamp(now),
          kind.code,
          replyTo,
          if (meta == null) null else jsonEncode(meta),
          if (ttl == null)
            null
          else
            chatTimestamp(now.add(Duration(seconds: ttl))),
        ],
      );
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
        [
          id,
          'chat_message',
          jsonEncode({
            'id': id,
            'chat_id': chatId,
            'body': text,
            'kind': kind.code,
            'reply_to': ?replyTo,
            'meta': ?meta,
          }),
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
            avatarPath: r['avatar_path'] as String?,
          ),
    ],
  );

  @override
  Future<Result<String, ChatFailure>> create({
    required List<String> memberIds,
    String? title,
    Duration? ttl,
  }) => _call('chat_create', {
    'p': {
      'id': uuid.v4(),
      'kind': title == null ? 'direct' : 'group',
      'title': ?title,
      'member_ids': memberIds,
      'ttl_seconds': ?ttl?.inSeconds,
    },
  }, (data) => data! as String);

  @override
  Stream<List<ChatPerson>> watchPeople(String chatId) {
    final me = _currentUserId();
    return _db
        .watch(
          '''
          SELECT m.user_id, m.display_name, m.avatar_path, m.is_buyer,
                 c.created_by
          FROM chat_members m JOIN chats c ON c.id = m.chat_id
          WHERE m.chat_id = ?
          ORDER BY m.user_id = ? DESC, m.display_name
          ''',
          parameters: [chatId, me],
        )
        .map(
          (rows) => [
            for (final row in rows)
              ChatPerson(
                userId: row['user_id']! as String,
                name: row['display_name'] as String?,
                avatarPath: row['avatar_path'] as String?,
                isBuyer: row['is_buyer'] == 1,
                me: row['user_id'] == me,
                creator: row['user_id'] == row['created_by'],
              ),
          ],
        );
  }

  @override
  Future<Result<void, ChatFailure>> updateGroup(
    String chatId, {
    String? title,
    String? photoPath,
  }) => _call('chat_group_update', {
    'p': {'chat_id': chatId, 'title': ?title, 'photo_path': ?photoPath},
  }, (_) {});

  @override
  Future<Result<void, ChatFailure>> addPeople(
    String chatId,
    List<String> userIds,
  ) => _call('chat_group_add', {
    'p': {'chat_id': chatId, 'member_ids': userIds},
  }, (_) {});

  @override
  Future<Result<void, ChatFailure>> removePerson(
    String chatId, {
    String? userId,
  }) => _call('chat_group_remove', {
    'p': {'chat_id': chatId, 'user_id': ?userId},
  }, (_) {});

  @override
  Future<Result<int, ChatFailure>> broadcastCount(String orgId) => _call(
    'chat_broadcast_count',
    {'p_org': orgId},
    (data) => (data as num?)?.toInt() ?? 0,
  );

  @override
  Future<Result<int, ChatFailure>> broadcast({
    required String id,
    required String orgId,
    required String body,
  }) => _call('chat_broadcast', {
    'p': {'id': id, 'org_id': orgId, 'body': body.trim()},
  }, (data) => (data as num?)?.toInt() ?? 0);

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
        _ when e.message == 'broadcast_too_often' =>
          const ChatBroadcastTooOften(),
        _ => ChatInvalid(e.message),
      });
    } on Exception catch (e) {
      _log.info('$function: нет связи', e);
      return const Err(ChatOffline());
    }
  }
}
