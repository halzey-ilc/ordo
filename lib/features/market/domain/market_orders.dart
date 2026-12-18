part of 'market.dart';

// Брони покупателя и брони глазами магазина.

enum OrderStatus {
  newOrder('new'),
  ready('ready'),
  completed('completed'),
  cancelled('cancelled');

  new(this.code);

  final String code;

  static OrderStatus fromCode(String? code) =>
      values.firstWhere((s) => s.code == code, orElse: () => newOrder);

  bool get isOpen => this == newOrder || this == ready;
}

/// Бронь покупателя.
@immutable
final class MarketOrder {
  const new({
    required this.id,
    required this.status,
    required this.code,
    required this.total,
    required this.createdAt,
    required this.shopName,
    required this.productName,
    required this.variantName,
    this.locationName,
    this.locationAddress,
    this.completedAt,
    this.warrantyMonths,
    this.imei,
    this.orgId,
  });

  factory fromRow(Map<String, Object?> row) => MarketOrder(
    orgId: row['org_id'] as String?,
    id: row['id']! as String,
    status: OrderStatus.fromCode(row['status'] as String?),
    code: row['code'] as String? ?? '',
    total: moneyFrom(row['total_minor'], row['currency']),
    createdAt: dateFrom(row['created_at']) ?? DateTime.now(),
    completedAt: dateFrom(row['completed_at']),
    shopName: row['shop_name'] as String? ?? '',
    locationName: row['location_name'] as String?,
    locationAddress: row['location_address'] as String?,
    productName: row['product_name'] as String? ?? '',
    variantName: row['variant_name'] as String? ?? '',
    warrantyMonths: (row['warranty_months'] as num?)?.toInt(),
    imei: row['imei'] as String?,
  );

  final String id;
  final OrderStatus status;
  final String code;
  final Money total;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String shopName;
  final String? locationName;
  final String? locationAddress;
  final String productName;
  final String variantName;
  final int? warrantyMonths;
  final String? imei;

  /// Магазин брони: написать ему. `null` — старый сервер без поля.
  final String? orgId;

  String get title =>
      variantName.isEmpty ? productName : '$productName · $variantName';

  DateTime? get warrantyUntil {
    final from = completedAt;
    final months = warrantyMonths;
    if (from == null || months == null || months == 0) return null;
    return DateTime(from.year, from.month + months, from.day);
  }
}

/// Бронь глазами магазина.
@immutable
final class ShopOrder {
  const new({
    required this.id,
    required this.status,
    required this.code,
    required this.total,
    required this.createdAt,
    required this.productName,
    required this.variantName,
    required this.variantId,
    required this.isSerial,
    this.buyerPhone,
    this.locationId,
    this.locationName,
  });

  factory fromRow(Map<String, Object?> row) => ShopOrder(
    id: row['id']! as String,
    status: OrderStatus.fromCode(row['status'] as String?),
    code: row['code'] as String? ?? '',
    total: moneyFrom(row['total_minor'], row['currency']),
    createdAt: dateFrom(row['created_at']) ?? DateTime.now(),
    buyerPhone: row['buyer_phone'] as String?,
    locationId: row['location_id'] as String?,
    locationName: row['location_name'] as String?,
    variantId: row['variant_id']! as String,
    productName: row['product_name'] as String? ?? '',
    variantName: row['variant_name'] as String? ?? '',
    isSerial: row['is_serial'] == true,
  );

  final String id;
  final OrderStatus status;
  final String code;
  final Money total;
  final DateTime createdAt;
  final String? buyerPhone;
  final String? locationId;
  final String? locationName;
  final String variantId;
  final String productName;
  final String variantName;
  final bool isSerial;

  String get title =>
      variantName.isEmpty ? productName : '$productName · $variantName';
}
