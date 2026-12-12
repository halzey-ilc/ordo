import 'package:meta/meta.dart';

/// Телефон этой модели, который можно продать прямо сейчас.
@immutable
final class ModelUnit {
  const new({
    required this.id,
    required this.variantId,
    required this.place,
    required this.receivedAt,
    this.imei,
    this.isUsed = false,
    this.batteryPct,
  });

  final String id;
  final String variantId;
  final String place;
  final DateTime receivedAt;
  final String? imei;
  final bool isUsed;
  final int? batteryPct;
}

/// Где лежит товар: остатки вариантов по точкам и сами телефоны.
@immutable
final class ProductStock {
  const new({this.places = const {}, this.units = const []});

  /// Остаток варианта по точкам: название точки и количество.
  final Map<String, List<(String, int)>> places;

  /// Телефоны в продаже, давние сверху: их продают первыми.
  final List<ModelUnit> units;

  int qtyOf(String variantId) =>
      (places[variantId] ?? const []).fold(0, (sum, p) => sum + p.$2);

  int get total => places.keys.fold(0, (sum, id) => sum + qtyOf(id));
}
