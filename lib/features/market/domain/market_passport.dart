part of 'market.dart';

// Паспорт вещи по IMEI.

/// Событие в истории телефона.
@immutable
final class PassportEvent {
  const new({required this.kind, required this.shop, this.at});

  final String kind;
  final String shop;
  final DateTime? at;
}

/// Паспорт вещи по IMEI.
@immutable
final class ItemPassport {
  const new({
    required this.found,
    this.imeiMasked,
    this.productName,
    this.variantName,
    this.condition,
    this.batteryPct,
    this.hasOpenDebt = false,
    this.warrantyUntil,
    this.history = const [],
  });

  factory fromJson(Map<String, Object?> json) => ItemPassport(
    found: json['found'] == true,
    imeiMasked: json['imei_masked'] as String?,
    productName: json['product_name'] as String?,
    variantName: json['variant_name'] as String?,
    condition: json['condition'] as String?,
    batteryPct: (json['battery_pct'] as num?)?.toInt(),
    hasOpenDebt: json['has_open_debt'] == true,
    warrantyUntil: dateFrom(json['warranty_until']),
    history: [
      for (final e in (json['history'] as List<Object?>? ?? const []))
        if (e is Map)
          PassportEvent(
            kind: e['kind'] as String? ?? '',
            shop: e['shop'] as String? ?? '',
            at: dateFrom(e['at']),
          ),
    ],
  );

  final bool found;
  final String? imeiMasked;
  final String? productName;
  final String? variantName;
  final String? condition;
  final int? batteryPct;
  final bool hasOpenDebt;
  final DateTime? warrantyUntil;
  final List<PassportEvent> history;
}
