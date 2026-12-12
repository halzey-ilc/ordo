import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/sales/data/sales_row_utils.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';

/// Собирает лидеров периода из строк чеков и возвратов.
///
/// [lines] — строки проданных чеков (`sales` с `sale_lines`, товаром и
/// вариантом), [refunds] — возвраты, [names] — имена из `profiles`.
/// Строки раньше [start] отбрасываются: SQL отбирает их с запасом.
SalesLeaders buildSalesLeaders({
  required List<Map<String, Object?>> lines,
  required List<Map<String, Object?>> refunds,
  required Map<String, String?> names,
  required DateTime start,
  required int limit,
  List<Map<String, Object?>> payments = const [],
  DateTime? end,
}) {
  bool outside(DateTime? at) =>
      at == null || at.isBefore(start) || (end != null && !at.isBefore(end));
  final products =
      <String, ({String name, String? product, int qty, int minor})>{};
  final sellers = <String, ({int minor, int checks, int refunds})>{};
  final countedSales = <String>{};
  ({int minor, int checks, int refunds}) seller(String id) =>
      sellers[id] ?? (minor: 0, checks: 0, refunds: 0);

  for (final row in lines) {
    final at = parseUtc(row['completed_at']);
    if (outside(at)) continue;
    final variantId = row['variant_id'] as String? ?? '';
    final name = [row['product'], row['variant']]
        .whereType<String>()
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .join(' ');
    final current = products[variantId];
    products[variantId] = (
      name: current?.name ?? name,
      product: row['product'] as String?,
      qty: (current?.qty ?? 0) + (row['qty'] as int? ?? 0),
      minor: (current?.minor ?? 0) + (row['line_minor'] as int? ?? 0),
    );
    // Чек попадает в выборку столько раз, сколько в нём строк:
    // выручку продавца считаем по чеку один раз.
    final sellerId = row['seller_id'] as String?;
    if (sellerId != null && countedSales.add(row['id']! as String)) {
      final s = seller(sellerId);
      sellers[sellerId] = (
        minor: s.minor + (row['total_minor'] as int? ?? 0),
        checks: s.checks + 1,
        refunds: s.refunds,
      );
    }
  }
  for (final row in refunds) {
    final at = parseUtc(row['created_at']);
    final by = row['created_by'] as String?;
    if (outside(at) || by == null) continue;
    final s = seller(by);
    sellers[by] = (minor: s.minor, checks: s.checks, refunds: s.refunds + 1);
  }

  final topProducts =
      [
        for (final p in products.values)
          TopProduct(
            name: p.name,
            product: p.product,
            qty: p.qty,
            revenue: Money(p.minor, Currency.kgs),
          ),
      ]..sort((a, b) {
        final byRevenue = b.revenue.amountMinor.compareTo(
          a.revenue.amountMinor,
        );
        return byRevenue != 0 ? byRevenue : b.qty.compareTo(a.qty);
      });
  final topSellers = [
    for (final MapEntry(key: id, value: s) in sellers.entries)
      TopSeller(
        sellerId: id,
        name: names[id],
        revenue: Money(s.minor, Currency.kgs),
        checks: s.checks,
        refunds: s.refunds,
      ),
  ]..sort((a, b) => b.revenue.amountMinor.compareTo(a.revenue.amountMinor));
  final byMethod = <PaymentMethod, int>{};
  for (final row in payments) {
    if (outside(parseUtc(row['completed_at']))) continue;
    final method = PaymentMethod.values
        .where((m) => m.code == row['method'])
        .firstOrNull;
    if (method == null) continue;
    byMethod[method] =
        (byMethod[method] ?? 0) + (row['amount_minor'] as int? ?? 0);
  }
  final methods = byMethod.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return SalesLeaders(
    payments: {for (final e in methods) e.key: Money(e.value, Currency.kgs)},
    products: topProducts.take(limit).toList(),
    sellers: topSellers.take(limit).toList(),
  );
}
