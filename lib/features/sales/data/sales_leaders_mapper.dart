import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';

/// Собирает лидеров периода из итогов, которые уже сложила база.
///
/// [products] — по строке на вариант (`product`, `variant`, `qty`, `minor`),
/// крупные сверху; [sellers] — выручка и число чеков продавца;
/// [refunds] — число возвратов по `created_by`; [payments] — сумма по
/// способу оплаты; [names] — имена из `profiles`.
SalesLeaders buildSalesLeaders({
  required List<Map<String, Object?>> products,
  required List<Map<String, Object?>> sellers,
  required List<Map<String, Object?>> refunds,
  required Map<String, String?> names,
  required int limit,
  List<Map<String, Object?>> payments = const [],
}) {
  final topProducts = [
    for (final row in products.take(limit))
      TopProduct(
        name: [row['product'], row['variant']]
            .whereType<String>()
            .map((part) => part.trim())
            .where((part) => part.isNotEmpty)
            .join(' '),
        product: row['product'] as String?,
        qty: row['qty'] as int? ?? 0,
        revenue: Money(row['minor'] as int? ?? 0, Currency.kgs),
      ),
  ];

  final refundCount = {
    for (final row in refunds) row['created_by']! as String: row['n']! as int,
  };
  final bySeller = {
    for (final row in sellers)
      row['seller_id']! as String: (
        minor: row['minor'] as int? ?? 0,
        checks: row['checks'] as int? ?? 0,
      ),
  };
  final topSellers = [
    for (final id in {...bySeller.keys, ...refundCount.keys})
      TopSeller(
        sellerId: id,
        name: names[id],
        revenue: Money(bySeller[id]?.minor ?? 0, Currency.kgs),
        checks: bySeller[id]?.checks ?? 0,
        refunds: refundCount[id] ?? 0,
      ),
  ]..sort((a, b) => b.revenue.amountMinor.compareTo(a.revenue.amountMinor));

  final byMethod = <PaymentMethod, int>{};
  for (final row in payments) {
    final method = PaymentMethod.values
        .where((m) => m.code == row['method'])
        .firstOrNull;
    if (method == null) continue;
    byMethod[method] = (byMethod[method] ?? 0) + (row['minor'] as int? ?? 0);
  }
  final methods = byMethod.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return SalesLeaders(
    payments: {for (final e in methods) e.key: Money(e.value, Currency.kgs)},
    products: topProducts,
    sellers: topSellers.take(limit).toList(),
  );
}
