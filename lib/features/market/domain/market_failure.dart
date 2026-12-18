part of 'market.dart';

// Ожидаемые ошибки Маркета.

/// Ошибки маркета.
sealed class MarketFailure extends Failure implements Exception {
  const new();
}

final class MarketNetworkError extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Нет связи';
}

final class MarketNotAvailable extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Товар уже не в наличии';
}

final class MarketRequestClosed extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Торг закрыт';
}

final class MarketBelowMinPrice extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Ниже минимальной цены';
}

/// Покупатель исчерпал просьбы о скидке в этом магазине.
final class MarketTooManyAsks extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'слишком много просьб о скидке';
}

final class MarketInvalidImei extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Неверный IMEI';
}

final class MarketNotAllowed extends MarketFailure {
  const new();

  @override
  String get debugMessage => 'Нет прав';
}

final class MarketUnexpected extends MarketFailure {
  const new(this.message);

  final String message;

  @override
  String get debugMessage => message;
}
