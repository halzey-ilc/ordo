/// Валюты, с которыми работает магазин.
///
/// Сомы — основная валюта учёта. Доллары и юани нужны для закупок: телефоны
/// оптом берут в USD, аксессуары в CNY, а продают в сомах.
enum Currency {
  kgs(code: 'KGS', decimals: 2, symbol: 'сом'),
  usd(code: 'USD', decimals: 2, symbol: r'$'),
  cny(code: 'CNY', decimals: 2, symbol: '¥');

  new({required this.code, required this.decimals, required this.symbol});

  /// Код ISO 4217, так валюта хранится в базе.
  final String code;

  /// Сколько знаков после запятой: у сома 2 (1 сом = 100 тыйын).
  final int decimals;

  /// Обозначение после суммы. «сом» одинаково по-русски и по-кыргызски,
  /// поэтому живёт здесь, а не в файлах локализации.
  final String symbol;

  /// Сколько минимальных единиц в одной основной: 100 для сома.
  int get minorPerMajor {
    var factor = 1;
    for (var i = 0; i < decimals; i++) {
      factor *= 10;
    }
    return factor;
  }

  /// Находит валюту по коду ISO из базы. `null`, если код незнаком.
  static Currency? fromCode(String code) {
    for (final currency in values) {
      if (currency.code == code) return currency;
    }
    return null;
  }
}

/// Попытка смешать две валюты без курса. Это ошибка в коде, а не в данных,
/// поэтому бросается как [Error], а не возвращается через `Result`.
final class CurrencyMismatchError extends Error {
  new(this.expected, this.actual);

  final Currency expected;
  final Currency actual;

  @override
  String toString() =>
      'CurrencyMismatchError: ожидалась ${expected.code}, '
      'получена ${actual.code}. Конвертируйте по явному курсу (FxRate).';
}
