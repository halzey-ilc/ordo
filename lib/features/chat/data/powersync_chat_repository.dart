import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/data/chat_rows.dart';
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

  @override
  Stream<List<ChatSummary>> watchChats() {
    final me = _currentUserId();
    if (me == null) return Stream.value(const []);
    return _db
        .watch(
          '$chatSummarySql ORDER BY pref.pinned_at IS NULL, '
          'COALESCE(last.created_at, c.created_at) DESC',
          parameters: [me],
        )
        .map((rows) => [for (final row in rows) chatSummary(row, me, _now())]);
  }

  @override
  Stream<ChatSummary?> watchChat(String chatId) {
    final me = _currentUserId();
    if (me == null) return Stream.value(null);
    return _db
        .watch('$chatSummarySql WHERE c.id = ?', parameters: [me, chatId])
        .map(
          (rows) => rows.isEmpty ? null : chatSummary(rows.first, me, _now()),
        );
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String chatId, {required int limit}) {
    final me = _currentUserId();
    return _db
        .watch(
          chatMessagesSql,
          parameters: [me, chatId, limit],
          // Галочка «отправлено» меняется, когда документ ушёл из очереди.
          triggerOnTables: const [
            'chat_messages',
            'chat_members',
            'chat_reactions',
            'ps_crud',
          ],
        )
        .map(
          (rows) => [
            for (final row in rows.toList().reversed)
              chatMessage(row, me, _now()),
          ],
        );
  }

  @override
  Future<int> depthOf(String chatId, String messageId) async {
    final row = await _db.get(
      'SELECT count(*) AS depth FROM chat_messages WHERE chat_id = ? '
      'AND created_at >= (SELECT created_at FROM chat_messages WHERE id = ?)',
      [chatId, messageId],
    );
    return (row['depth'] as num?)?.toInt() ?? 0;
  }

  // Регистр русских букв SQLite не знает, поэтому сравниваем здесь.
  @override
  Future<List<String>> search(String chatId, String query) async {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+'));
    if (words.first.isEmpty) return const [];
    final rows = await _db.getAll(
      'SELECT id, body FROM chat_messages '
      'WHERE chat_id = ? AND deleted_at IS NULL ORDER BY created_at DESC',
      [chatId],
    );
    return [
      for (final row in rows)
        if (words.every((row['body']! as String).toLowerCase().contains))
          row['id']! as String,
    ];
  }

  @override
  Future<void> send(
    String chatId,
    String body, {
    String? replyTo,
    List<ChatMention> mentions = const [],
  }) => _post(
    chatId,
    body,
    replyTo: replyTo,
    meta: mentions.isEmpty
        ? null
        : {
            'mentions': [for (final m in mentions) m.toMeta()],
          },
  );

  @override
  Future<void> edit(String messageId, String body) async {
    final text = body.trim();
    if (text.isEmpty) return;
    await _document(
      'chat_message_edit',
      {'id': messageId, 'body': text},
      [
        (
          'UPDATE chat_messages SET body = ?, edited_at = ? WHERE id = ?',
          [text, chatTimestamp(_now()), messageId],
        ),
      ],
    );
  }

  @override
  Future<void> delete(String messageId) => _document(
    'chat_message_delete',
    {'id': messageId},
    [
      (
        'UPDATE chat_messages SET deleted_at = ?, '
            "body = 'Сообщение удалено', kind = 'text', meta = NULL, "
            'reply_to = NULL WHERE id = ?',
        [chatTimestamp(_now()), messageId],
      ),
      ('DELETE FROM chat_reactions WHERE message_id = ?', [messageId]),
    ],
  );

  @override
  Future<void> react(ChatMessage message, ChatReaction? reaction) async {
    final me = _currentUserId();
    if (me == null) return;
    final id = uuid.v4();
    await _document(
      'chat_react',
      {'id': id, 'message_id': message.id, 'code': ?reaction?.name},
      [
        (
          'DELETE FROM chat_reactions WHERE message_id = ? AND user_id = ?',
          [message.id, me],
        ),
        if (reaction != null)
          (
            'INSERT INTO chat_reactions (id, chat_id, message_id, user_id, '
                'code, created_at) VALUES (?, ?, ?, ?, ?, ?)',
            [
              id,
              message.chatId,
              message.id,
              me,
              reaction.name,
              chatTimestamp(_now()),
            ],
          ),
      ],
    );
  }

  @override
  Future<void> setPinned(String chatId, {required bool value}) => _prefs(
    chatId,
    'pinned_at',
    value ? chatTimestamp(_now()) : null,
    {'pinned': value},
  );

  @override
  Future<void> setMuted(String chatId, {required bool value}) =>
      _prefs(chatId, 'muted', value ? 1 : 0, {'muted': value});

  /// Моя настройка чата. Строка одна на участника, id у них общий.
  Future<void> _prefs(
    String chatId,
    String column,
    Object? value,
    Map<String, Object?> payload,
  ) async {
    final me = _currentUserId();
    if (me == null) return;
    await _document(
      'chat_prefs',
      {'chat_id': chatId, ...payload},
      [
        _ensurePrefs(chatId, me),
        (
          'UPDATE chat_prefs SET $column = ? WHERE chat_id = ? AND user_id = ?',
          [value, chatId, me],
        ),
      ],
    );
  }

  static (String, List<Object?>) _ensurePrefs(String chatId, String me) => (
    'INSERT INTO chat_prefs (id, chat_id, user_id, muted) '
        'SELECT m.id, m.chat_id, m.user_id, 0 FROM chat_members m '
        'WHERE m.chat_id = ? AND m.user_id = ? '
        'AND NOT EXISTS (SELECT 1 FROM chat_prefs p WHERE p.id = m.id)',
    [chatId, me],
  );

  /// Меняет строки на телефоне и кладёт документ в очередь одной
  /// транзакцией: экран отвечает сразу, сервер узнаёт, когда есть связь.
  Future<void> _document(
    String kind,
    Map<String, Object?> payload,
    List<(String, List<Object?>)> local,
  ) => _db.writeTransaction((tx) async {
    for (final (sql, args) in local) {
      await tx.execute(sql, args);
    }
    await tx.execute(
      'INSERT INTO $documentOutboxTable (id, kind, payload) VALUES (?, ?, ?)',
      [uuid.v4(), kind, jsonEncode(payload)],
    );
  });

  @override
  Future<Result<void, ChatFailure>> pinMessage(
    String chatId,
    String? messageId,
  ) => _call('chat_pin', {
    'p': {'chat_id': chatId, 'message_id': messageId},
  }, (_) {});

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
      final expires = parseChatTime(row['expires']);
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
    await _document(
      'chat_hide',
      {'chat_id': chatId, 'at': at},
      [
        (
          'UPDATE chat_members SET hidden_at = ? '
              'WHERE chat_id = ? AND user_id = ?',
          [at, chatId, me],
        ),
      ],
    );
  }

  @override
  Future<Map<String, DateTime>> presence(List<String> userIds) async {
    final result = await _call(
      'chat_presence',
      {'p_users': userIds},
      (data) => {
        for (final row in data as List<Object?>? ?? const [])
          if (row case {'user_id': final String id, 'seen_at': final String at})
            id: ?parseChatTime(at),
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
      SELECT max(x.created_at) AS last_at,
        max(COALESCE(m.last_read_at, ''), COALESCE(p.read_at, '')) AS read_at
      FROM chat_members m
      LEFT JOIN chat_prefs p ON p.id = m.id
      LEFT JOIN chat_messages x
        ON x.chat_id = m.chat_id AND x.sender_id <> m.user_id
      WHERE m.chat_id = ? AND m.user_id = ?
      ''',
      [chatId, me],
    );
    final lastAt = row?['last_at'] as String?;
    final readAt = row?['read_at'] as String? ?? '';
    if (lastAt == null || readAt.compareTo(lastAt) >= 0) return;
    await _document(
      'chat_read',
      {'chat_id': chatId, 'read_at': lastAt},
      [
        _ensurePrefs(chatId, me),
        (
          'UPDATE chat_prefs SET read_at = ? WHERE chat_id = ? AND user_id = ?',
          [lastAt, chatId, me],
        ),
        (
          'UPDATE chat_members SET last_read_at = ? '
              'WHERE chat_id = ? AND user_id = ?',
          [lastAt, chatId, me],
        ),
      ],
    );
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
  Future<Result<ChatContact?, ChatFailure>> findByPhone(String phone) => _call(
    'chat_find_person',
    {'p_phone': phone},
    (data) => switch ((data as List<Object?>?)?.firstOrNull) {
      final Map<String, Object?> r => ChatContact(
        userId: r['user_id']! as String,
        name: r['full_name'] as String?,
        role: 'person',
        orgName: '',
        avatarPath: r['avatar_path'] as String?,
      ),
      _ => null,
    },
  );

  @override
  Future<Result<List<ChatContact>, ChatFailure>> findByNickname(
    String nickname,
  ) => _call(
    'chat_find_by_nickname',
    {'p_query': nickname},
    (data) => [
      for (final row in data as List<Object?>? ?? const [])
        if (row case final Map<String, Object?> r)
          ChatContact(
            userId: r['user_id']! as String,
            name: r['full_name'] as String?,
            nickname: r['nickname'] as String?,
            role: 'person',
            orgName: '',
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
                 m.nickname, m.is_admin, c.created_by
          FROM chat_members m JOIN chats c ON c.id = m.chat_id
          WHERE m.chat_id = ?
          ORDER BY m.user_id = ? DESC, m.user_id = c.created_by DESC,
                   m.is_admin DESC, m.display_name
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
                nickname: row['nickname'] as String?,
                admin:
                    row['is_admin'] == 1 || row['user_id'] == row['created_by'],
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
    bool? adminsOnly,
  }) => _call('chat_group_update', {
    'p': {
      'chat_id': chatId,
      'title': ?title,
      'photo_path': ?photoPath,
      'admins_only': ?adminsOnly,
    },
  }, (_) {});

  @override
  Future<Result<void, ChatFailure>> setAdmin(
    String chatId,
    String userId, {
    required bool value,
  }) => _call('chat_group_admin', {
    'p': {'chat_id': chatId, 'user_id': userId, 'admin': value},
  }, (_) {});

  @override
  Future<Result<String, ChatFailure>> groupCode(
    String chatId, {
    bool reset = false,
  }) => _call('chat_group_code', {
    'p': {'chat_id': chatId, 'reset': reset},
  }, (data) => data! as String);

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
        _ when e.message == 'lookup_too_often' => const ChatLookupTooOften(),
        _ => ChatInvalid(e.message),
      });
    } on Exception catch (e) {
      _log.info('$function: нет связи', e);
      return const Err(ChatOffline());
    }
  }
}
