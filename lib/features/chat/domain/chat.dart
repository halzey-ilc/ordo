import 'package:meta/meta.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/domain/chat_failure.dart';
import 'package:ordo/features/chat/domain/chat_message.dart';

export 'chat_failure.dart';
export 'chat_message.dart';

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
    this.orgId,
    this.orderId,
    this.ttl,
    this.lastSenderName,
    this.lastKind = MessageKind.text,
    this.readByOthersAt,
    this.otherPhone,
    this.otherUserId,
    this.hiddenAt,
    this.buyerName,
    this.photoPath,
    this.mineGroup = false,
    this.iAmAdmin = false,
    this.adminsOnly = false,
    this.membersCount = 2,
    this.pinnedAt,
    this.muted = false,
    this.mentioned = false,
    this.pinnedMessageId,
    this.pinnedText,
    this.otherNickname,
  });

  final String id;
  final ChatKind kind;

  /// Магазин, которому пишет покупатель.
  final String? orgId;

  /// Бронь, с которой начался разговор.
  final String? orderId;

  /// Срок жизни сообщений. `null` — обычный чат, иначе инкогнито.
  final Duration? ttl;

  /// Автор последнего сообщения: в группе он стоит перед текстом.
  final String? lastSenderName;
  final MessageKind lastKind;

  /// До какого времени чат прочитал хотя бы один собеседник.
  final DateTime? readByOthersAt;

  /// Телефон коллеги в личном чате. Профили команды видит только
  /// руководитель, у продавца здесь `null`.
  final String? otherPhone;

  /// Когда я убрал чат из списка. Новое сообщение его возвращает.
  final DateTime? hiddenAt;

  /// Фото группы, собеседника или покупателя, который разрешил его показать.
  final String? photoPath;

  /// Группу создал я: могу убирать людей.
  final bool mineGroup;

  /// Могу менять группу, закреплять и убирать сообщения.
  final bool iAmAdmin;

  /// Пишут только администраторы.
  final bool adminsOnly;

  /// Сколько людей в чате вместе со мной.
  final int membersCount;

  /// Когда я закрепил чат вверху списка.
  final DateTime? pinnedAt;

  /// Без звука: счётчик серый и не входит в общий.
  final bool muted;

  /// Среди непрочитанных есть сообщение, где позвали меня.
  final bool mentioned;

  /// Сообщение, закреплённое над перепиской, и его текст.
  final String? pinnedMessageId;
  final String? pinnedText;

  /// Ник собеседника в личном чате.
  final String? otherNickname;

  bool get isGroup => kind == ChatKind.group || kind == ChatKind.floor;

  /// Можно ли мне писать сюда.
  bool get canWrite => !adminsOnly || iAmAdmin;

  /// Закрепить сообщение над перепиской.
  bool get canPin => isGroup ? iAmAdmin : !iAmBuyer;

  bool get isHidden =>
      hiddenAt != null && !(activityAt?.isAfter(hiddenAt!) ?? false);

  /// Собеседник в личном чате, покупатель в чате магазина.
  final String? otherUserId;

  /// Имя покупателя, если он разрешил его показывать.
  final String? buyerName;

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

  bool get isIncognito => ttl != null;

  /// Прочитано ли моё сообщение, отправленное в [at].
  bool readAt(DateTime at) =>
      readByOthersAt != null && !readByOthersAt!.isBefore(at);

  /// Чат с покупателем глазами магазина.
  bool get isClient => kind == ChatKind.customer && !iAmBuyer;

  /// Как назвать чат в списке. `null` — покупатель без имени: экран
  /// подставит «Покупатель».
  String? get displayTitle => switch (kind) {
    ChatKind.group || ChatKind.floor => title,
    // Покупатель сам решает, видно ли магазину его имя.
    ChatKind.customer => iAmBuyer ? title : buyerName,
    ChatKind.direct => otherNames.nonNulls.firstOrNull,
  };

  /// Для сортировки: пустой чат — по времени создания.
  DateTime? get activityAt => lastMessageAt ?? createdAt;
}

/// Коллега, с которым можно начать чат.
@immutable
final class ChatContact {
  const new({
    required this.userId,
    required this.role,
    required this.orgName,
    this.name,
    this.avatarPath,
    this.nickname,
  });

  final String userId;
  final String? name;
  final String? nickname;

  /// owner, admin, seller или person — знакомый не из магазина.
  final String role;
  final String orgName;
  final String? avatarPath;
}

/// Участник чата на экране «О чате».
@immutable
final class ChatPerson {
  const new({
    required this.userId,
    required this.me,
    required this.isBuyer,
    required this.creator,
    this.name,
    this.avatarPath,
    this.nickname,
    this.admin = false,
  });

  final String userId;
  final String? nickname;

  /// Администратор группы; создатель — всегда.
  final bool admin;
  final bool me;
  final bool isBuyer;

  /// Создал группу.
  final bool creator;
  final String? name;
  final String? avatarPath;
}

/// Фильтр списка «Сообщения».
enum ChatFilter {
  all,

  /// Личные с коллегами.
  direct,

  /// Смены, точки и этажи.
  groups,

  /// Покупатели из Market.
  clients,

  /// Чаты с исчезающими сообщениями.
  incognito;

  bool accepts(ChatSummary chat) => switch (this) {
    ChatFilter.all => true,
    ChatFilter.clients => chat.isClient,
    ChatFilter.direct => chat.kind == ChatKind.direct && !chat.isIncognito,
    ChatFilter.incognito => chat.isIncognito,
    ChatFilter.groups => chat.isGroup,
  };
}

/// Поиск по названию, людям и последнему сообщению. [title] — название, как
/// его видит человек.
bool chatMatches(ChatSummary chat, String title, String query) {
  final text = [
    title,
    ...chat.otherNames.nonNulls,
    ?chat.otherNickname,
    ?chat.lastMessage,
  ].join(' ').toLowerCase();
  return query.toLowerCase().split(RegExp(r'\s+')).every(text.contains);
}

/// Сколько непрочитанных во всех чатах: счётчик у кнопки «Сообщения». Чат
/// без звука не считаем, если только в нём не позвали меня.
int totalUnread(Iterable<ChatSummary> chats) =>
    chats.fold(0, (sum, c) => sum + (c.muted && !c.mentioned ? 0 : c.unread));

/// Переписка. Сообщения пишутся в локальную базу и уходят через очередь
/// PowerSync, поэтому отправка работает без сети. Создание чата — онлайн.
abstract interface class ChatRepository {
  Stream<List<ChatSummary>> watchChats();

  /// Один чат: шапка экрана переписки. `null` — ещё не пришёл с сервера.
  Stream<ChatSummary?> watchChat(String chatId);

  /// Последние [limit] сообщений от старых к новым.
  Stream<List<ChatMessage>> watchMessages(String chatId, {required int limit});

  /// Сколько сообщений от конца переписки до [messageId] вместе с ним.
  /// Ноль — сообщения уже нет.
  Future<int> depthOf(String chatId, String messageId);

  /// Сообщения, где есть все слова запроса, от новых к старым.
  Future<List<String>> search(String chatId, String query);

  /// Отправить сообщение. Пустой текст не отправляется.
  /// [replyTo] — id сообщения, на которое отвечают.
  Future<void> send(
    String chatId,
    String body, {
    String? replyTo,
    List<ChatMention> mentions,
  });

  /// Исправить свой текст.
  Future<void> edit(String messageId, String body);

  /// Удалить у всех: на месте сообщения остаётся след.
  Future<void> delete(String messageId);

  /// Поставить отметку; `null` — снять свою.
  Future<void> react(ChatMessage message, ChatReaction? reaction);

  /// Закрепить чат вверху моего списка.
  Future<void> setPinned(String chatId, {required bool value});

  /// Не считать непрочитанное в этом чате.
  Future<void> setMuted(String chatId, {required bool value});

  /// Закрепить сообщение над перепиской; `null` — открепить.
  Future<Result<void, ChatFailure>> pinMessage(
    String chatId,
    String? messageId,
  );

  /// Показать товар с ценой.
  Future<void> sendItem(String chatId, ChatItem item);

  /// Счёт: за что и сколько.
  Future<void> sendInvoice(String chatId, ChatItem invoice);

  Future<void> sendPassport(String chatId, ChatPassport passport);

  /// Отправить [file], уже сохранённый в хранилище чатов.
  Future<void> sendFile(
    String chatId,
    MessageKind kind,
    ChatFile file, {
    String? caption,
  });

  /// Убрать чат из списка до следующего сообщения.
  Future<void> hide(String chatId);

  /// Чаты инкогнито и файлы их живых сообщений. Остальные файлы этих
  /// чатов на телефоне больше не нужны.
  Future<Map<String, Set<String>>> incognitoFiles();

  /// Отмечает меня «в сети» и говорит, когда были [userIds]. Без сети —
  /// пусто.
  Future<Map<String, DateTime>> presence(List<String> userIds);

  /// Всё, что сейчас в чате, прочитано.
  Future<void> markRead(String chatId);

  Future<Result<List<ChatContact>, ChatFailure>> contacts();

  /// Человек по полному номеру; `null` — нет такого или он не хочет, чтобы
  /// его находили. Найденному можно написать.
  Future<Result<ChatContact?, ChatFailure>> findByPhone(String phone);

  /// Люди, чей ник начинается с [nickname]; нужны хотя бы четыре буквы.
  Future<Result<List<ChatContact>, ChatFailure>> findByNickname(
    String nickname,
  );

  /// Личный чат ([title] = `null`, один участник) или группа. Возвращает
  /// id чата; личный чат с тем же человеком вернётся существующий.
  Future<Result<String, ChatFailure>> create({
    required List<String> memberIds,
    String? title,
    Duration? ttl,
  });

  /// Кто в чате: я первый, дальше по имени.
  Stream<List<ChatPerson>> watchPeople(String chatId);

  /// Название и фото группы. [photoPath] — файл в хранилище аватаров.
  Future<Result<void, ChatFailure>> updateGroup(
    String chatId, {
    String? title,
    String? photoPath,
    bool? adminsOnly,
  });

  /// Назначить администратора группы или снять.
  Future<Result<void, ChatFailure>> setAdmin(
    String chatId,
    String userId, {
    required bool value,
  });

  /// Код входа в группу. [reset] — новый, старый перестаёт действовать.
  Future<Result<String, ChatFailure>> groupCode(String chatId, {bool reset});

  Future<Result<void, ChatFailure>> addPeople(
    String chatId,
    List<String> userIds,
  );

  /// Убрать человека; `null` — выйти самому.
  Future<Result<void, ChatFailure>> removePerson(
    String chatId, {
    String? userId,
  });

  /// Сколько покупателей получит рассылку магазина.
  Future<Result<int, ChatFailure>> broadcastCount(String orgId);

  /// Рассылка всем покупателям магазина, не чаще раза в сутки. [id]
  /// создаёт экран: повтор после обрыва связи не отправит второй раз.
  Future<Result<int, ChatFailure>> broadcast({
    required String id,
    required String orgId,
    required String body,
  });

  /// Покупатель пишет магазину; [orderId] — бронь, о которой речь.
  Future<Result<String, ChatFailure>> openShopChat(
    String orgId, {
    String? orderId,
  });
}
