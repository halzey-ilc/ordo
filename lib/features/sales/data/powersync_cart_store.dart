import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/cart_store.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';

final _log = Logger('cart');

/// Черновики кассы в локальной таблице: одна строка на продавца, на сервер
/// не уходит.
final class PowerSyncCartStore implements CartStore {
  new({required this._db, required this._currentUserId});

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;

  @override
  Future<SavedCarts> load() async {
    final user = _currentUserId();
    if (user == null) return const SavedCarts();
    final row = await _db.getOptional(
      'SELECT payload FROM $cartDraftsTable WHERE id = ?',
      [user],
    );
    final payload = row?['payload'] as String?;
    if (payload == null) return const SavedCarts();
    try {
      final json = jsonDecode(payload) as Map<String, Object?>;
      return SavedCarts(
        current: switch (json['current']) {
          final Map<String, Object?> c => _cart(c),
          _ => null,
        },
        held: [for (final c in json['held']! as List) _cart(c as _Json)],
      );
    } on Object catch (error, stack) {
      // Формат сменился после обновления: касса важнее старого черновика.
      _log.warning('Черновик кассы не прочитан', error, stack);
      return const SavedCarts();
    }
  }

  @override
  Future<void> save(SavedCarts carts) async {
    final user = _currentUserId();
    if (user == null) return;
    final payload = jsonEncode({
      'current': carts.current == null ? null : _cartJson(carts.current!),
      'held': [for (final c in carts.held) _cartJson(c)],
    });
    await _db.execute(
      'INSERT OR REPLACE INTO $cartDraftsTable (id, payload) VALUES (?, ?)',
      [user, payload],
    );
  }
}

typedef _Json = Map<String, Object?>;

_Json _cartJson(HeldCart cart) => {
  'held_at': cart.heldAt.toUtc().toIso8601String(),
  'until': cart.until?.toUtc().toIso8601String(),
  'lines': [
    for (final l in cart.lines)
      {
        'variant': _variantJson(l.variant),
        'unit_id': l.unitId,
        'imei': l.imei,
        'qty': l.qty,
        'price': _moneyJson(l.unitPrice),
        'discount': _moneyJson(l.discount),
      },
  ],
  'trade_in': switch (cart.tradeIn) {
    final t? => {
      'variant': _variantJson(t.variant),
      'valuation': _moneyJson(t.valuation),
      'imei': t.imei?.value,
      'condition': t.condition,
      'battery': t.batteryPct,
    },
    null => null,
  },
  'customer': switch (cart.customer) {
    final c? => {'id': c.id, 'name': c.name, 'phone': c.phone},
    null => null,
  },
};

HeldCart _cart(_Json json) => HeldCart(
  heldAt: DateTime.parse(json['held_at']! as String),
  until: switch (json['until']) {
    final String at => DateTime.parse(at).toLocal(),
    _ => null,
  },
  lines: [
    for (final l in (json['lines']! as List).cast<_Json>())
      CartLine(
        variant: _variant(l['variant']! as _Json),
        unitId: l['unit_id'] as String?,
        imei: l['imei'] as String?,
        qty: l['qty']! as int,
        unitPrice: _money(l['price'])!,
        discount: _money(l['discount']),
      ),
  ],
  tradeIn: switch (json['trade_in']) {
    final _Json t => TradeIn(
      variant: _variant(t['variant']! as _Json),
      valuation: _money(t['valuation'])!,
      imei: switch (t['imei']) {
        final String v => Imei.parse(v).valueOrNull,
        _ => null,
      },
      condition: t['condition']! as String,
      batteryPct: t['battery'] as int?,
    ),
    _ => null,
  },
  customer: switch (json['customer']) {
    final _Json c => Customer(
      id: c['id'] as String?,
      name: c['name']! as String,
      phone: c['phone'] as String?,
    ),
    _ => null,
  },
);

_Json _variantJson(StockVariant v) => {
  'variant_id': v.variantId,
  'product_id': v.productId,
  'product': v.productName,
  'name': v.variantName,
  'serial': v.isSerial,
  'sale': _moneyJson(v.salePrice),
  'min': _moneyJson(v.minPrice),
  'barcode': v.barcode,
  'warranty': v.warrantyMonths,
  'photo': v.photoPath,
};

StockVariant _variant(_Json json) => StockVariant(
  variantId: json['variant_id']! as String,
  productId: json['product_id']! as String,
  productName: json['product']! as String,
  variantName: json['name']! as String,
  isSerial: json['serial']! as bool,
  salePrice: _money(json['sale'])!,
  minPrice: _money(json['min'])!,
  barcode: json['barcode'] as String?,
  warrantyMonths: json['warranty'] as int?,
  photoPath: json['photo'] as String?,
);

List<Object>? _moneyJson(Money? money) =>
    money == null ? null : [money.amountMinor, money.currency.name];

Money? _money(Object? json) => switch (json) {
  [final int minor, final String currency] => Money(
    minor,
    Currency.values.byName(currency),
  ),
  _ => null,
};
