import 'package:ordo/core/result/result.dart';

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

/// Номера или ники перебирают слишком часто.
final class ChatLookupTooOften extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Превышено число поисков по номеру в час';
}

/// Рассылка уже была за последние сутки.
final class ChatBroadcastTooOften extends ChatFailure {
  const new();

  @override
  String get debugMessage => 'Рассылка не чаще раза в сутки';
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
