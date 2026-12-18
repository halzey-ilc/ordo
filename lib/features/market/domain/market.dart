/// Сущности Ordo Market. Файл собирает части по темам: витрина, брони,
/// Торг, магазин, паспорт вещи, ошибки.
library;

import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';

part 'market_catalog.dart';
part 'market_orders.dart';
part 'market_torg.dart';
part 'market_shop.dart';
part 'market_passport.dart';
part 'market_failure.dart';

/// Деньги из ответа сервера: сумма в тыйынах и код валюты.
Money moneyFrom(Object? minor, Object? currency) => Money(
  (minor as num?)?.toInt() ?? 0,
  Currency.fromCode(currency as String? ?? 'KGS') ?? Currency.kgs,
);

/// Время из ответа сервера в часовом поясе телефона.
DateTime? dateFrom(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;
