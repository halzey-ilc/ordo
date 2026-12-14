import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/assistant/domain/assistant_command.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';
import 'package:ordo/features/assistant/domain/assistant_task.dart';
import 'package:ordo/features/assistant/domain/run_assistant_task.dart';
import 'package:ordo/features/catalog/domain/catalog_repository.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/domain/product_stock.dart';
import 'package:ordo/features/fines/domain/fine_repository.dart';
import 'package:ordo/features/sales/domain/sale_repository.dart';
import 'package:ordo/features/sales/domain/shift.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_repository.dart';

class _Stock extends Mock implements StockRepository;

class _Sales extends Mock implements SaleRepository;

class _Fines extends Mock implements FineRepository;

class _Catalog extends Mock implements CatalogRepository;

class _Shifts extends Mock implements ShiftRepository;

Money _som(int value) => Money.major(value, Currency.kgs);

StockVariant _variant(String id, int price, {int min = 0}) => StockVariant(
  variantId: id,
  productId: 'p',
  productName: 'iPhone 13',
  variantName: id,
  isSerial: true,
  salePrice: _som(price),
  minPrice: _som(min),
);

void main() {
  final now = DateTime(2026, 12, 12, 12);
  late _Stock stock;
  late _Catalog catalog;
  late _Shifts shifts;
  late RunAssistantTask run;

  setUp(() {
    stock = _Stock();
    catalog = _Catalog();
    shifts = _Shifts();
    run = RunAssistantTask(
      stock: stock,
      sales: _Sales(),
      fines: _Fines(),
      catalog: catalog,
      shifts: shifts,
      now: () => now,
    );
  });

  group('разбор фраз', () {
    test('открыть раздел', () {
      for (final (phrase, section) in [
        ('Открой склад', AssistantSection.stock),
        ('перейди в чаты', AssistantSection.chats),
        ('Открой кассу', AssistantSection.cashier),
        ('открой отчёты', AssistantSection.reports),
      ]) {
        final task = AssistantTask.parse(phrase);
        expect((task as OpenTask).section, section, reason: phrase);
      }
    });

    test('расход: сумма и статья', () {
      final task = AssistantTask.parse('Запиши расход 1 500 на такси');
      expect((task as ExpenseTask).amount, _som(1500));
      expect(task.category, ExpenseCategory.taxi);
      final rent = AssistantTask.parse('Потратил 20 тысяч на аренду');
      expect((rent as ExpenseTask).amount, _som(20000));
      expect(rent.category, ExpenseCategory.rent);
    });

    test('расход без суммы не угадываем', () {
      expect(AssistantTask.parse('Запиши расход'), isA<UnknownTask>());
    });

    test('цена: модель с числом не путается с ценой', () {
      for (final phrase in [
        'Поставь цену iPhone 13 52000',
        'Поставь цену iPhone 13 52 000 сом',
        'Поставь цену iPhone 13 на 52 тысячи',
      ]) {
        final task = AssistantTask.parse(phrase);
        expect((task as PriceTask).query, 'iphone 13', reason: phrase);
        expect(task.price, _som(52000), reason: phrase);
      }
    });

    test('уценка не больше 30 процентов', () {
      int percent(String phrase) =>
          (AssistantTask.parse(phrase) as StalePriceTask).percent;
      expect(percent('Уцени залежавшееся на 5%'), 5);
      expect(percent('Уцени залежавшееся'), 5);
      expect(percent('Уцени залежавшееся на 90%'), 30);
    });

    test('несколько дел делятся только перед глаголом', () {
      expect(splitPhrase('Проверь магазин и открой склад'), [
        'Проверь магазин',
        'открой склад',
      ]);
      expect(splitPhrase('Отложи чехол и стекло'), ['Отложи чехол и стекло']);
      expect(splitPhrase('  '), isEmpty);
    });
  });

  test('без Турбо изменения не готовятся', () async {
    final result = await run(AssistantTask.parse('Запиши расход 500'), null);
    expect(result, isA<TurboOnlyResult>());
  });

  test('цены меняет только владелец или администратор', () async {
    final result = await run(
      AssistantTask.parse('Поставь цену iPhone 13 52000'),
      null,
      turbo: true,
    );
    expect(result, isA<NotAllowedResult>());
  });

  test('цена готовится, но без подтверждения не пишется', () async {
    when(() => stock.searchVariants('iphone 13'))
        .thenAnswer((_) async => [_variant('a', 52900), _variant('b', 52000)]);
    final result = await run(
      AssistantTask.parse('Поставь цену iPhone 13 52000'),
      null,
      turbo: true,
      manager: true,
    );
    final change = (result as ConfirmResult).change as PriceChange;
    // Вариант, где цена уже такая, не предлагаем.
    expect(change.edits.single.variantId, 'a');
    verifyNever(() => catalog.setPrices(any()));

    when(() => catalog.setPrices(change.edits))
        .thenAnswer((_) async => const Ok(null));
    expect(await run.apply(change, null), isA<ChangedResult>());
    verify(() => catalog.setPrices(change.edits)).called(1);
  });

  test('уценка: только лежащие варианты и не ниже минимальной цены', () async {
    when(catalog.watchProducts).thenAnswer(
      (_) => Stream.value([
        CatalogProduct(
          id: 'p',
          name: 'iPhone 13',
          tracking: ProductTracking.serial,
          variantCount: 3,
          onHand: 3,
          oldestReceivedAt: DateTime(2026, 10),
        ),
      ]),
    );
    ModelUnit unit(String variant, DateTime at) =>
        ModelUnit(id: variant, variantId: variant, place: '', receivedAt: at);
    when(() => catalog.watchProductStock('p')).thenAnswer(
      (_) => Stream.value(
        ProductStock(
          units: [
            unit('old', DateTime(2026, 10)),
            unit('floor', DateTime(2026, 10)),
            unit('fresh', DateTime(2026, 12, 10)),
          ],
        ),
      ),
    );
    when(() => stock.searchVariants('')).thenAnswer(
      (_) async => [
        _variant('old', 52900),
        _variant('floor', 52900, min: 52000),
        _variant('fresh', 52900),
      ],
    );
    final result = await run(
      AssistantTask.parse('Уцени залежавшееся на 5%'),
      null,
      turbo: true,
      manager: true,
    );
    final edits = ((result as ConfirmResult).change as PriceChange).edits;
    expect(
      {for (final e in edits) e.variantId: e.to},
      {'old': _som(50200), 'floor': _som(52000)},
    );
  });
}
