import 'dart:convert';

import 'package:ordo/features/chat/domain/chat.dart';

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

/// Время сервера или базы в часовом поясе телефона.
DateTime? parseChatTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// Чаты с тем, что показывает список. Параметр — мой id.
///
/// Последнее сообщение берём из локальных строк, а не из
/// `chats.last_message`: своё сообщение видно в списке сразу, до ответа
/// сервера. Прочитано — дальняя из двух отметок: личная приходит сразу,
/// общая в большой группе отстаёт (0032).
const chatSummarySql = '''
  SELECT c.id, c.kind, c.title, c.created_at, c.invite_code, c.org_id,
    c.order_id, c.ttl_seconds, c.photo_path, c.admins_only,
    c.pinned_message_id, me.is_buyer, me.is_admin,
    c.created_by = me.user_id AS mine_group,
    me.hidden_at, pref.pinned_at, pref.muted,
    (SELECT pin.body FROM chat_messages pin
       WHERE pin.id = c.pinned_message_id) AS pinned_text,
    (SELECT group_concat(COALESCE(o.display_name, ''), char(31))
       FROM chat_members o
       WHERE o.chat_id = c.id AND o.user_id <> me.user_id) AS others,
    (SELECT count(*) FROM chat_members o
       WHERE o.chat_id = c.id AND o.user_id <> me.user_id) AS others_count,
    (SELECT count(*) FROM chat_messages x
       WHERE x.chat_id = c.id AND x.sender_id <> me.user_id
         AND x.deleted_at IS NULL
         AND x.created_at > max(COALESCE(me.last_read_at, ''),
                                COALESCE(pref.read_at, ''))) AS unread,
    EXISTS (SELECT 1 FROM chat_messages x
       WHERE x.chat_id = c.id AND x.sender_id <> me.user_id
         AND x.created_at > max(COALESCE(me.last_read_at, ''),
                                COALESCE(pref.read_at, ''))
         AND x.meta LIKE '%"mentions"%'
         AND x.meta LIKE '%' || me.user_id || '%') AS mentioned,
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
    CASE WHEN c.kind = 'direct' THEN
      (SELECT o.nickname FROM chat_members o
         WHERE o.chat_id = c.id AND o.user_id <> me.user_id LIMIT 1)
    END AS other_nickname,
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
  LEFT JOIN chat_prefs pref ON pref.id = me.id
  LEFT JOIN chat_messages last ON last.id = (
    SELECT x.id FROM chat_messages x WHERE x.chat_id = c.id
    ORDER BY x.created_at DESC LIMIT 1)
''';

ChatSummary chatSummary(Map<String, Object?> row, String me, DateTime now) {
  final count = (row['others_count'] as num?)?.toInt() ?? 0;
  final names = (row['others'] as String?)?.split('\u001f') ?? const [];
  final ttl = (row['ttl_seconds'] as num?)?.toInt();
  // Истёкшее сообщение сервер удалит сам, но до синхронизации его текст
  // не должен висеть в списке.
  final expires = parseChatTime(row['last_expires']);
  final gone = expires != null && !expires.isAfter(now);
  final mineGroup = row['mine_group'] == 1;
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
    membersCount: count + 1,
    unread: (row['unread'] as num?)?.toInt() ?? 0,
    mentioned: row['mentioned'] == 1,
    iAmBuyer: row['is_buyer'] == 1,
    lastMessage: gone ? null : row['last_body'] as String?,
    lastMessageAt: parseChatTime(row['last_at']),
    lastFromMe: row['last_sender'] == me,
    createdAt: parseChatTime(row['created_at']),
    inviteCode: row['invite_code'] as String?,
    orgId: row['org_id'] as String?,
    orderId: row['order_id'] as String?,
    ttl: ttl == null ? null : Duration(seconds: ttl),
    lastSenderName: row['last_sender_name'] as String?,
    lastKind: MessageKind.fromCode(row['last_kind'] as String?),
    readByOthersAt: parseChatTime(row['read_at']),
    otherPhone: row['other_phone'] as String?,
    otherUserId: row['other_user'] as String?,
    otherNickname: row['other_nickname'] as String?,
    hiddenAt: parseChatTime(row['hidden_at']),
    pinnedAt: parseChatTime(row['pinned_at']),
    muted: row['muted'] == 1,
    // Покупатель видит магазин, а не продавцов поимённо.
    photoPath: row['is_buyer'] == 1
        ? null
        : (row['photo_path'] ?? row['other_avatar']) as String?,
    buyerName: row['buyer_name'] as String?,
    mineGroup: mineGroup,
    iAmAdmin: mineGroup || row['is_admin'] == 1,
    adminsOnly: row['admins_only'] == 1,
    pinnedMessageId: row['pinned_message_id'] as String?,
    pinnedText: row['pinned_text'] as String?,
  );
}

/// Последние сообщения чата от новых к старым. Параметры: мой id, чат,
/// сколько строк.
const chatMessagesSql = r'''
  SELECT x.id, x.chat_id, x.sender_id, x.body, x.created_at,
         x.kind, x.ref_id, x.meta, x.expires_at, x.edited_at, x.deleted_at,
         m.display_name, m.is_buyer, m.avatar_path,
         q.id AS quote_id, q.body AS quote_body, q.sender_id AS quote_sender,
         qm.display_name AS quote_name,
         (SELECT group_concat(r.code) FROM chat_reactions r
            WHERE r.message_id = x.id) AS reactions,
         (SELECT r.code FROM chat_reactions r
            WHERE r.message_id = x.id AND r.user_id = ?) AS my_reaction,
         EXISTS (SELECT 1 FROM ps_crud c
           WHERE c.data ->> '$.id' = x.id) AS pending
  FROM chat_messages x
  LEFT JOIN chat_members m
    ON m.chat_id = x.chat_id AND m.user_id = x.sender_id
  LEFT JOIN chat_messages q ON q.id = x.reply_to
  LEFT JOIN chat_members qm
    ON qm.chat_id = q.chat_id AND qm.user_id = q.sender_id
  WHERE x.chat_id = ?
  ORDER BY x.created_at DESC
  LIMIT ?
''';

ChatMessage chatMessage(Map<String, Object?> row, String? me, DateTime now) {
  final meta = switch (row['meta']) {
    final String raw => jsonDecode(raw),
    _ => null,
  };
  final data = meta is Map<String, Object?> ? meta : const <String, Object?>{};
  final kind = MessageKind.fromCode(row['kind'] as String?);
  final quote = row['quote_body'] as String?;
  final reactions = <ChatReaction, int>{};
  for (final code in (row['reactions'] as String? ?? '').split(',')) {
    if (ChatReaction.fromCode(code) case final reaction?) {
      reactions.update(reaction, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  return ChatMessage(
    id: row['id']! as String,
    chatId: row['chat_id']! as String,
    senderId: row['sender_id']! as String,
    body: row['body'] as String? ?? '',
    createdAt: parseChatTime(row['created_at']) ?? now,
    mine: row['sender_id'] == me,
    senderName: row['display_name'] as String?,
    fromBuyer: row['is_buyer'] == 1,
    senderAvatar: row['avatar_path'] as String?,
    kind: kind,
    refId: row['ref_id'] as String?,
    quote: quote == null
        ? null
        : ChatQuote(
            messageId: row['quote_id'] as String?,
            body: quote,
            mine: row['quote_sender'] == me,
            senderName: row['quote_name'] as String?,
          ),
    item: kind == MessageKind.item || kind == MessageKind.invoice
        ? ChatItem.fromMeta(data)
        : null,
    file: ChatFile.fromMeta(data),
    passport: kind == MessageKind.passport ? ChatPassport.fromMeta(data) : null,
    caption: data['caption'] as String?,
    mentions: [
      if (data['mentions'] case final List<Object?> people)
        for (final raw in people) ?ChatMention.fromMeta(raw),
    ],
    reactions: reactions,
    myReaction: ChatReaction.fromCode(row['my_reaction'] as String?),
    edited: row['edited_at'] != null,
    deleted: row['deleted_at'] != null,
    expiresAt: parseChatTime(row['expires_at']),
    pending: row['pending'] == 1,
  );
}
