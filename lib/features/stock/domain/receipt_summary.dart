import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/domain/stock.dart';

/// Строка проверки прихода (F-05): одна модель со всеми её штуками.
@immutable
final class ReceiptGroup {
  const new({required this.variant, required this.qty, this.unitCost});

  final StockVariant variant;
  final int qty;

  /// Закупка за штуку. `null` — не введена или у строк модели разная.
  final Money? unitCost;

  /// Сумма по строке. `null` — без закупки не посчитать.
  Money? get total => unitCost?.times(qty);
}

/// Сводка прихода перед проведением: что в порядке, а что проверить.
@immutable
final class ReceiptSummary {
  const new _({
    required this.ready,
    required this.needsCost,
    required this.units,
    required this.total,
  });

  /// Группирует строки по модели в порядке первого появления.
  ///
  /// [checkCosts] — `false` для продавца: закупку он не видит и не вводит,
  /// поэтому для него без цены не значит «проверить».
  factory of(
    List<ReceiptLine> lines, {
    required bool checkCosts,
    required Currency currency,
  }) {
    final order = <String>[];
    final byVariant = <String, List<ReceiptLine>>{};
    for (final line in lines) {
      final id = line.variant.variantId;
      if (byVariant.containsKey(id)) {
        byVariant[id]!.add(line);
      } else {
        order.add(id);
        byVariant[id] = [line];
      }
    }
    final ready = <ReceiptGroup>[];
    final needsCost = <ReceiptGroup>[];
    var total = Money.zero(currency);
    for (final id in order) {
      final group = byVariant[id]!;
      final costs = group.map((l) => l.unitCost).toSet();
      final cost = costs.length == 1 ? costs.single : null;
      final item = ReceiptGroup(
        variant: group.first.variant,
        qty: group.fold(0, (sum, l) => sum + l.qty),
        unitCost: cost,
      );
      if (checkCosts && cost == null) {
        needsCost.add(item);
      } else {
        ready.add(item);
      }
      for (final line in group) {
        if (line.unitCost case final c? when c.currency == currency) {
          total += c.times(line.qty);
        }
      }
    }
    return ReceiptSummary._(
      ready: List.unmodifiable(ready),
      needsCost: List.unmodifiable(needsCost),
      units: lines.fold(0, (sum, l) => sum + l.qty),
      total: total,
    );
  }

  final List<ReceiptGroup> ready;

  /// Модели без закупочной цены или с разной ценой у штук.
  final List<ReceiptGroup> needsCost;

  /// Всего штук в приходе.
  final int units;

  /// Сумма закупки по введённым ценам, в валюте прихода.
  final Money total;
}
