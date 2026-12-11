import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/count_widgets.dart';

final _variant = StockVariant(
  variantId: 'v1',
  productId: 'p1',
  productName: 'Чехол',
  variantName: '',
  isSerial: false,
  salePrice: Money.major(500, Currency.kgs),
  minPrice: Money.major(400, Currency.kgs),
);

CountItem _item(int expected, int counted) =>
    CountItem(variant: _variant, expected: expected, counted: counted);

void main() {
  test('статус строки: не отмечено, мало, сходится, лишнее', () {
    expect(_item(3, 0).status, CountStatus.pending);
    expect(_item(3, 1).status, CountStatus.short);
    expect(_item(3, 3).status, CountStatus.matched);
    expect(_item(3, 4).status, CountStatus.extra);
    // Ничего не ждали и ничего не нашли — сходится.
    expect(_item(0, 0).status, CountStatus.matched);
  });

  test('прогресс не растёт от лишнего', () {
    final progress = countProgress([_item(3, 5), _item(2, 1)]);
    expect(progress.counted, 4);
    expect(progress.expected, 5);
  });

  test('фильтры: «не найдено» и «расхождения»', () {
    expect(CountFilter.missing.accepts(CountStatus.pending), isTrue);
    expect(CountFilter.missing.accepts(CountStatus.extra), isFalse);
    expect(CountFilter.diff.accepts(CountStatus.extra), isTrue);
    expect(CountFilter.diff.accepts(CountStatus.pending), isFalse);
    expect(CountFilter.all.accepts(CountStatus.matched), isTrue);
  });
}
