part of 'market.dart';

// Магазин на Маркете: настройки витрины, контакты, часы работы.

/// Витрина и правила агента магазина (F-10).
@immutable
final class MarketSettings {
  const new({
    this.showcaseEnabled = false,
    this.agentEnabled = false,
    this.maxDiscountPct = 3,
    this.gift,
    this.ordersToday = 0,
    this.soldWeek = 0,
    this.minMarginPct = 5,
    this.maxDiscount = const Money(200000, Currency.kgs),
    this.askFrom,
    this.showcaseItems = 0,
  });

  factory fromRow(Map<String, Object?> row) => MarketSettings(
    showcaseEnabled: row['showcase_enabled'] == true,
    agentEnabled: row['agent_enabled'] == true,
    maxDiscountPct: (row['max_discount_pct'] as num?)?.toInt() ?? 3,
    gift: row['gift'] as String?,
    ordersToday: (row['orders_today'] as num?)?.toInt() ?? 0,
    soldWeek: (row['sold_week'] as num?)?.toInt() ?? 0,
    minMarginPct: (row['min_margin_pct'] as num?)?.toInt() ?? 5,
    maxDiscount: moneyFrom(row['max_discount_minor'] ?? 200000, 'KGS'),
    askFrom: row['ask_from_minor'] == null
        ? null
        : moneyFrom(row['ask_from_minor'], 'KGS'),
    showcaseItems: (row['showcase_items'] as num?)?.toInt() ?? 0,
  );

  final bool showcaseEnabled;
  final bool agentEnabled;

  /// Старое правило в процентах; агент теперь считает скидку в сомах.
  final int maxDiscountPct;

  /// Подарки к цене: «чехол, стекло».
  final String? gift;
  final int ordersToday;
  final int soldWeek;

  /// Агент не опускается ниже закупки плюс этот процент.
  final int minMarginPct;

  /// Скидка от ценника не больше этой суммы.
  final Money maxDiscount;

  /// С этой цены агент спрашивает владельца. `null` — никогда.
  final Money? askFrom;

  /// Сколько товаров сейчас на витрине.
  final int showcaseItems;

  MarketSettings copyWith({
    bool? showcaseEnabled,
    bool? agentEnabled,
    String? gift,
    int? minMarginPct,
    Money? maxDiscount,
    Money? Function()? askFrom,
  }) => MarketSettings(
    showcaseEnabled: showcaseEnabled ?? this.showcaseEnabled,
    agentEnabled: agentEnabled ?? this.agentEnabled,
    maxDiscountPct: maxDiscountPct,
    gift: gift ?? this.gift,
    ordersToday: ordersToday,
    soldWeek: soldWeek,
    minMarginPct: minMarginPct ?? this.minMarginPct,
    maxDiscount: maxDiscount ?? this.maxDiscount,
    askFrom: askFrom == null ? this.askFrom : askFrom(),
    showcaseItems: showcaseItems,
  );
}

/// Как связаться с магазином.
@immutable
final class ShopContact {
  const new({this.phone, this.replyMinutes, this.name, this.online = false});

  /// Номер для WhatsApp и звонка. `null` — владелец его не указал.
  final String? phone;

  /// Обычная скорость ответа. `null` — переписок пока мало.
  final int? replyMinutes;

  /// Кто отвечает покупателям. `null` — владелец имя не указал.
  final String? name;

  /// Кто-то из магазина сейчас в приложении.
  final bool online;
}

/// Часы работы магазина по местному времени, «10:00» – «20:00».
@immutable
final class ShopHours {
  const new({required this.opens, required this.closes});

  final String opens;
  final String closes;

  /// Закрытие раньше открытия — магазин работает за полночь.
  bool isOpen(DateTime now) {
    final at = now.hour * 60 + now.minute;
    final from = _minutes(opens);
    final to = _minutes(closes);
    return from <= to ? at >= from && at < to : at >= from || at < to;
  }

  static int _minutes(String time) {
    final [hour, minute] = time.split(':').map(int.parse).toList();
    return hour * 60 + minute;
  }
}
