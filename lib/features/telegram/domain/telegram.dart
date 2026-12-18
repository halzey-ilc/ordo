import 'package:ordo/core/result/result.dart';

/// Отчёт и тревоги владельцу в Telegram (ADR 0019).
abstract interface class TelegramRepository {
  /// Подключён ли мой Telegram к этому магазину. Меняется, когда сервер
  /// получил «Start» в боте и синхронизация принесла настройку.
  Stream<bool> watchConnected(String orgId);

  /// Ссылка на бота с одноразовым кодом: открыть её — значит подключить.
  Future<Result<Uri, TelegramFailure>> link(String orgId);

  Future<Result<void, TelegramFailure>> unlink(String orgId);
}

/// Ожидаемые ошибки подключения.
sealed class TelegramFailure extends Failure implements Exception {
  const new();
}

/// Бот ещё не заведён на сервере: ждём токен владельца.
final class TelegramNotConfigured extends TelegramFailure {
  const new();

  @override
  String get debugMessage => 'bot is not configured';
}

/// Отчёт с прибылью подключает только владелец.
final class TelegramNotAllowed extends TelegramFailure {
  const new();

  @override
  String get debugMessage => 'owner only';
}

final class TelegramOffline extends TelegramFailure {
  const new();

  @override
  String get debugMessage => 'no connection';
}
