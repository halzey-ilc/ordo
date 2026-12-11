import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/receipt_summary.dart';
import 'package:ordo/features/stock/domain/stock.dart';

StockVariant _variant(String id, {bool serial = true}) => StockVariant(
  variantId: id,
  productId: 'p$id',
  productName: 'Модель $id',
  variantName: '',
  isSerial: serial,
  salePrice: Money.major(100, Currency.kgs),
  minPrice: Money.major(90, Currency.kgs),
);

Imei _imei(String body) {
  // Контрольная цифра по Луну подбирается перебором: тесту так проще.
  for (var d = 0; d < 10; d++) {
    final imei = Imei.parse('$body$d').valueOrNull;
    if (imei != null) return imei;
  }
  throw StateError('no check digit');
}

Money _som(int som) => Money.major(som, Currency.kgs);

void main() {
  final phone = _variant('1');
  final cable = _variant('2', serial: false);

  test('строки одной модели складываются, порядок — как сканировали', () {
    final summary = ReceiptSummary.of(
      [
        ReceiptLine(
          variant: phone,
          imei1: _imei('35391181902413'),
          unitCost: _som(66500),
        ),
        ReceiptLine(variant: cable, qty: 5, unitCost: _som(200)),
        ReceiptLine(
          variant: phone,
          imei1: _imei('35391181902414'),
          unitCost: _som(66500),
        ),
      ],
      checkCosts: true,
      currency: Currency.kgs,
    );
    expect(summary.ready.map((g) => g.variant.variantId), ['1', '2']);
    expect(summary.ready.first.qty, 2);
    expect(summary.ready.first.total, _som(133000));
    expect(summary.units, 7);
    expect(summary.total, _som(134000));
    expect(summary.needsCost, isEmpty);
  });

  test('без цены или с разной ценой — «проверить»', () {
    final summary = ReceiptSummary.of(
      [
        ReceiptLine(
          variant: phone,
          imei1: _imei('35391181902413'),
          unitCost: _som(66500),
        ),
        ReceiptLine(
          variant: phone,
          imei1: _imei('35391181902414'),
          unitCost: _som(65000),
        ),
        ReceiptLine(variant: cable, qty: 2),
      ],
      checkCosts: true,
      currency: Currency.kgs,
    );
    expect(summary.needsCost.map((g) => g.variant.variantId), ['1', '2']);
    expect(summary.needsCost.first.unitCost, isNull);
    // Введённые цены всё равно в итоге.
    expect(summary.total, _som(131500));
  });

  test('продавцу без цен проверять нечего', () {
    final summary = ReceiptSummary.of(
      [ReceiptLine(variant: cable, qty: 2)],
      checkCosts: false,
      currency: Currency.kgs,
    );
    expect(summary.needsCost, isEmpty);
    expect(summary.ready.single.qty, 2);
    expect(summary.total, _som(0));
  });
}
