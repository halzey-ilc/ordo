/// Где стоит первая точка магазина. Для торговых центров название точки
/// известно заранее, его не нужно вводить руками.
enum ShopPlace {
  /// ЦУМ «Айчурек».
  tsum('ЦУМ'),

  /// ТЦ «Old Bishkek».
  oldBishkek('Old Bishkek'),

  /// Другое место: название точки вводит владелец.
  other(null);

  new(this.locationName);

  /// Название точки в базе (`locations.name`). `null` — вводит владелец.
  final String? locationName;
}
