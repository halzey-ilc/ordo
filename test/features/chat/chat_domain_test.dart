import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/domain/chat_message.dart';

ChatSummary _chat({
  ChatKind kind = ChatKind.direct,
  int unread = 0,
  bool iAmBuyer = false,
  bool muted = false,
  bool mentioned = false,
  bool adminsOnly = false,
  bool iAmAdmin = false,
  Duration? ttl,
  String? title,
  String? buyerName,
  List<String?> otherNames = const [],
  DateTime? lastMessageAt,
  DateTime? createdAt,
  DateTime? hiddenAt,
  DateTime? readByOthersAt,
  String? lastMessage,
}) => ChatSummary(
  id: 'c1',
  kind: kind,
  unread: unread,
  iAmBuyer: iAmBuyer,
  muted: muted,
  mentioned: mentioned,
  adminsOnly: adminsOnly,
  iAmAdmin: iAmAdmin,
  ttl: ttl,
  title: title,
  buyerName: buyerName,
  otherNames: otherNames,
  lastMessageAt: lastMessageAt,
  createdAt: createdAt,
  hiddenAt: hiddenAt,
  readByOthersAt: readByOthersAt,
  lastMessage: lastMessage,
);

void main() {
  group('список чатов', () {
    test('чат без звука не считается, если меня не позвали', () {
      expect(
        totalUnread([
          _chat(unread: 3),
          _chat(unread: 5, muted: true),
          _chat(unread: 2, muted: true, mentioned: true),
        ]),
        5,
      );
    });

    test('название: группа, покупатель по своему выбору, коллега', () {
      expect(_chat(kind: ChatKind.group, title: 'Смена').displayTitle, 'Смена');
      expect(
        _chat(kind: ChatKind.customer, buyerName: 'Айгуль').displayTitle,
        'Айгуль',
      );
      expect(
        _chat(
          kind: ChatKind.customer,
          iAmBuyer: true,
          title: 'Tech Ala',
        ).displayTitle,
        'Tech Ala',
      );
      expect(_chat(kind: ChatKind.customer).displayTitle, isNull);
      expect(_chat(otherNames: [null, 'Нурлан']).displayTitle, 'Нурлан');
    });

    test('фильтры: клиенты, личные, инкогнито, группы', () {
      final client = _chat(kind: ChatKind.customer);
      final secret = _chat(ttl: const Duration(days: 1));
      final group = _chat(kind: ChatKind.floor);
      expect(ChatFilter.clients.accepts(client), isTrue);
      expect(
        ChatFilter.clients.accepts(
          _chat(kind: ChatKind.customer, iAmBuyer: true),
        ),
        isFalse,
      );
      expect(ChatFilter.direct.accepts(secret), isFalse);
      expect(ChatFilter.incognito.accepts(secret), isTrue);
      expect(ChatFilter.groups.accepts(group), isTrue);
      expect(ChatFilter.all.accepts(client), isTrue);
    });

    test('поиск по названию, людям и последнему сообщению', () {
      final chat = _chat(
        otherNames: ['Нурлан'],
        lastMessage: 'Есть iPhone 15?',
      );
      expect(chatMatches(chat, 'Нурлан', 'iphone'), isTrue);
      expect(chatMatches(chat, 'Нурлан', 'нурлан 15'), isTrue);
      expect(chatMatches(chat, 'Нурлан', 'samsung'), isFalse);
    });

    test('скрытый чат возвращается с новым сообщением', () {
      final hidden = DateTime(2026, 12, 10);
      expect(
        _chat(hiddenAt: hidden, createdAt: DateTime(2026, 12, 1)).isHidden,
        isTrue,
      );
      expect(
        _chat(hiddenAt: hidden, lastMessageAt: DateTime(2026, 12, 11)).isHidden,
        isFalse,
      );
    });

    test('писать в канал админов может только админ', () {
      expect(_chat(kind: ChatKind.group, adminsOnly: true).canWrite, isFalse);
      expect(
        _chat(kind: ChatKind.group, adminsOnly: true, iAmAdmin: true).canWrite,
        isTrue,
      );
      expect(_chat(kind: ChatKind.group).canPin, isFalse);
      expect(_chat(kind: ChatKind.customer, iAmBuyer: true).canPin, isFalse);
    });

    test('галочка «прочитано» — если собеседник читал не раньше', () {
      final chat = _chat(readByOthersAt: DateTime(2026, 12, 18, 12));
      expect(chat.readAt(DateTime(2026, 12, 18, 11)), isTrue);
      expect(chat.readAt(DateTime(2026, 12, 18, 13)), isFalse);
      expect(_chat().readAt(DateTime(2026)), isFalse);
    });
  });

  group('сообщение', () {
    final sent = DateTime(2026, 12, 16, 10);
    ChatMessage message({
      bool mine = true,
      bool pending = false,
      bool deleted = false,
      MessageKind kind = MessageKind.text,
      DateTime? expiresAt,
    }) => ChatMessage(
      id: 'm1',
      chatId: 'c1',
      senderId: 'u1',
      body: 'Привет',
      createdAt: sent,
      mine: mine,
      pending: pending,
      deleted: deleted,
      kind: kind,
      expiresAt: expiresAt,
    );

    test('своё можно исправить и удалить 48 часов', () {
      final soon = sent.add(const Duration(hours: 47));
      final late = sent.add(const Duration(hours: 49));
      expect(message().canEdit(soon), isTrue);
      expect(message().canDelete(late), isFalse);
      expect(message(mine: false).canDelete(soon), isFalse);
      expect(message(deleted: true).canDelete(soon), isFalse);
    });

    test('неотправленное и не текст не исправляются', () {
      final soon = sent.add(const Duration(minutes: 1));
      expect(message(pending: true).canEdit(soon), isFalse);
      expect(message(kind: MessageKind.photo).canEdit(soon), isFalse);
      expect(message(kind: MessageKind.photo).canDelete(soon), isTrue);
    });

    test('исчезающее сообщение пропадает в свой срок', () {
      final m = message(expiresAt: sent.add(const Duration(hours: 1)));
      expect(m.expired(sent), isFalse);
      expect(m.expired(sent.add(const Duration(hours: 1))), isTrue);
      expect(message().expired(DateTime(2030)), isFalse);
    });

    test('файл: длительность, волна в пределах 0..100, обратно в meta', () {
      final file = ChatFile.fromMeta({
        'path': 'c1/voice.m4a',
        'ms': 4200,
        'wave': [10, 250, -5, 'x'],
      })!;
      expect(file.duration, const Duration(milliseconds: 4200));
      expect(file.wave, [10, 100, 0]);
      expect(file.toMeta(), {
        'path': 'c1/voice.m4a',
        'ms': 4200,
        'wave': [10, 100, 0],
      });
      expect(ChatFile.fromMeta({'name': 'без пути'}), isNull);
    });

    test('упоминание: только с id и именем', () {
      expect(ChatMention.fromMeta({'id': 'u2', 'name': 'Айбек'})?.toMeta(), {
        'id': 'u2',
        'name': 'Айбек',
      });
      expect(ChatMention.fromMeta({'id': 'u2'}), isNull);
    });
  });
}
