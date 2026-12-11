import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';

/// Вид чата.
enum ChatKind {
  /// Личный чат двух коллег.
  direct('direct'),

  /// Группа коллег с названием.
  group('group'),

  /// Покупатель из Ordo Market пишет магазину.
  customer('customer'),

  /// Группа продавцов разных магазинов этажа: вход по коду, карточки
  /// товара «для своих» и сделки между магазинами (F-22).
  floor('floor');

  new(this.code);

  final String code;

  static ChatKind fromCode(String? code) =>
      values.firstWhere((k) => k.code == code, orElse: () => direct);
}

/// Чат в списке «Сообщения».
@immutable
final class ChatSummary {
  const new({
    required this.id,
    required this.kind,
    required this.unread,
    required this.iAmBuyer,
    this.title,
    this.otherNames = const [],
    this.lastMessage,
    this.lastMessageAt,
    this.lastFromMe = false,
    this.createdAt,
    this.inviteCode,
  });

  final String id;
  final ChatKind kind;

  /// Код входа в группу этажа: им делятся с соседями по этажу.
  final String? inviteCode;

  /// Название группы или магазина (у чата покупателя).
  final String? title;

  /// Имена других участников. У покупателя имени нет — там `null`.
  final List<String?> otherNames;

  final String? lastMessage;
  final DateTime? lastMessageAt;
  final bool lastFromMe;
  final DateTime? createdAt;

  /// Непрочитанные сообщения других людей.
  final int unread;

  /// Я покупатель в этом чате: вижу магазин, а не продавцов поимённо.
  final bool iAmBuyer;

  /// Чат с покупателем глазами магазина.
  bool get isClient => kind == ChatKind.customer && !iAmBuyer;

  /// Как назвать чат в списке. `null` — покупатель без имени: экран
  /// подставит «Покупатель».
  String? get displayTitle => switch (kind) {
    ChatKind.group || ChatKind.floor => title,
    ChatKind.customer => iAmBuyer ? title : null,
    ChatKind.direct => otherNames.nonNulls.firstOrNull,
  };

  /// Для сортировки: пустой чат — по времени создания.
  DateTime? get activityAt => lastMessageAt ?? createdAt;
}

/// Что за сообщение: текст или карточка от сервера.
enum MessageKind {
  text('text'),

  /// Карточка товара «для своих» в группе этажа.
  offer('offer'),

  /// Сделка между магазинами по карточке.
  deal('deal');

  new(this.code);

  final String code;

  static MessageKind fromCode(String? code) =>
      values.firstWhere((k) => k.code == code, orElse: () => text);
}

/// Сообщение в переписке.
@immutable
final class ChatMessage {
  const new({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.body,
    required this.createdAt,
    required this.mine,
    this.senderName,
    this.fromBuyer = false,
    this.kind = MessageKind.text,
    this.refId,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String body;
  final DateTime createdAt;
  final bool mine;

  /// Имя автора на момент входа в чат. `null` — покупатель или без имени.
  final String? senderName;
  final bool fromBuyer;
  final MessageKind kind;

  /// id карточки или сделки для [MessageKind.offer] и [MessageKind.deal].
  final String? refId;
}

/// Коллега, с которым можно начать чат.
@immutable
final class ChatContact {
  const new({
    required this.userId,
    required this.role,
    required this.orgName,
    this.name,
  });

  final String userId;
  final String? name;

  /// owner, admin или seller.
  final String role;
  final String orgName;
}

/// Фильтр списка «Сообщения».
enum ChatFilter {
  all,

  /// Покупатели из Market.
  clients,

  /// Коллеги: личные и группы.
  team;

  bool accepts(ChatSummary chat) => switch (this) {
    ChatFilter.all => true,
    ChatFilter.clients => chat.isClient,
    ChatFilter.team => chat.kind != ChatKind.customer,
  };
}

/// Сколько непрочитанных во всех чатах: счётчик у кнопки «Сообщения».
int totalUnread(Iterable<ChatSummary> chats) =>
    chats.fold(0, (sum, c) => sum + c.unread);

/// Ожидаемые ошибки чатов.
sealed class ChatFailure extends Failure implements Exception {
  const new();
}

/// Нет сети: создать чат или написать магазину можно только онлайн.
final class ChatOffline extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи с сервером';
}

/// Сервер не пустил: не коллега или чужой чат.
final class ChatNotAllowed extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Нет доступа';
}

/// Неверные данные: группа без названия, пустой состав.
final class ChatInvalid extends ChatFailure {
  const new(this.message);

  final String message;

  @override
  String get debugMessage => message;
}

/// Ожидаемые ошибки сделки и карточки.
final class FloorRejected extends ChatFailure {
  const new(this.reason);

  final FloorRejection reason;

  @override
  String get debugMessage => reason.name;
}

/// Почему сервер не принял карточку или сделку.
enum FloorRejection {
  /// Столько нет на складе или в карточке уже разобрали.
  notInStock,

  /// Свою карточку не забирают.
  ownShop,

  /// Код группы не найден.
  unknownCode,

  /// Прочее: неверная цена, количество.
  invalid;

  static FloorRejection fromMessage(String message) => switch (message) {
    'offer_not_in_stock' || 'offer_not_enough' => notInStock,
    'offer_own_shop' => ownShop,
    'floor_code_unknown' => unknownCode,
    _ => invalid,
  };
}

/// Переписка. Сообщения пишутся в локальную базу и уходят через очередь
/// PowerSync, поэтому отправка работает без сети. Создание чата — онлайн.
abstract interface class ChatRepository {
  Stream<List<ChatSummary>> watchChats();

  /// Один чат: шапка экрана переписки. `null` — ещё не пришёл с сервера.
  Stream<ChatSummary?> watchChat(String chatId);

  /// Сообщения от старых к новым.
  Stream<List<ChatMessage>> watchMessages(String chatId);

  /// Отправить сообщение. Пустой текст не отправляется.
  Future<void> send(String chatId, String body);

  /// Всё, что сейчас в чате, прочитано.
  Future<void> markRead(String chatId);

  Future<Result<List<ChatContact>, ChatFailure>> contacts();

  /// Личный чат ([title] = `null`, один участник) или группа. Возвращает
  /// id чата; личный чат с тем же человеком вернётся существующий.
  Future<Result<String, ChatFailure>> create({
    required List<String> memberIds,
    String? title,
  });

  /// Покупатель пишет магазину; [orderId] — бронь, о которой речь.
  Future<Result<String, ChatFailure>> openShopChat(
    String orgId, {
    String? orderId,
  });
}
