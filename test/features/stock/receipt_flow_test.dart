import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/domain/goods_draft.dart';
import 'package:ordo/features/stock/presentation/goods_form_fields.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/stock.dart';

class _Stock extends Mock implements StockRepository;

Money _som(int v) => Money.major(v, Currency.kgs);

StockVariant _variant(String id, {bool serial = true}) => StockVariant(
  variantId: id,
  productId: 'p-$id',
  productName: id,
  variantName: '',
  isSerial: serial,
  salePrice: _som(1000),
  minPrice: _som(900),
);

final Imei _a = Imei.parse('352099001761481').valueOrNull!;
final Imei _b = Imei.parse('356938035643809').valueOrNull!;
final Imei _c = Imei.parse('490154203237518').valueOrNull!;

class _Place extends CurrentLocation {
  @override
  WorkLocation? build() =>
      const WorkLocation(id: 'l1', orgId: 'org-1', name: 'ЦУМ');

  // Тесту нужен один вход, геттер тут лишний.
  // ignore: use_setters_to_change_properties
  void go(WorkLocation? place) => state = place;
}

void main() {
  late _Stock stock;
  late ProviderContainer container;
  late ReceiptViewModel vm;
  ReceiptState state() => container.read(receiptViewModelProvider);

  void knows(String code, ScanMatch match) =>
      when(() => stock.lookup(code)).thenAnswer((_) async => match);

  setUp(() {
    stock = _Stock();
    when(() => stock.lookup(any())).thenAnswer(
      (i) async => UnknownCode(i.positionalArguments.first as String),
    );
    for (final i in [_a, _b, _c]) {
      knows(i.value, NewImei(i));
    }
    knows('ean-15', VariantMatch(_variant('iPhone 15')));
    knows('ean-a55', VariantMatch(_variant('Galaxy A55')));
    knows('ean-case', VariantMatch(_variant('Чехол', serial: false)));
    container = ProviderContainer(
      overrides: [
        stockRepositoryProvider.overrideWithValue(stock),
        currentLocationProvider.overrideWith(_Place.new),
      ],
    );
    addTearDown(container.dispose);
    vm = container.read(receiptViewModelProvider.notifier);
  });

  test('коробка целиком: модель и два IMEI — один телефон', () async {
    final result = await vm.onRead(
      ScanRead(imeis: [_a, _b], barcode: 'ean-15'),
    );
    expect(result, ScanFeedback.added);
    final line = state().lines.single;
    expect(line.variant.productName, 'iPhone 15');
    expect((line.imei1, line.imei2), (_a, _b));
  });

  test('следующая коробка без штрихкода — той же модели', () async {
    await vm.onRead(ScanRead(imeis: [_a], barcode: 'ean-15'));
    await vm.onRead(ScanRead(imeis: [_b]));
    expect(state().lines.map((l) => l.variant.productName).toSet(), {
      'iPhone 15',
    });
    expect(state().count, 2);
  });

  test('незнакомый штрихкод не получает прежнюю модель', () async {
    await vm.onRead(ScanRead(imeis: [_a], barcode: 'ean-15'));
    final result = await vm.onRead(ScanRead(imeis: [_b], barcode: 'ean-new'));
    expect(result, ScanFeedback.attention);
    expect(state().count, 1);
    final prompt = state().prompt! as PickModelPrompt;
    expect((prompt.imei, prompt.barcode), (_b, 'ean-new'));
  });

  test('второй IMEI позже дописывается к тому же телефону', () async {
    await vm.onRead(ScanRead(imeis: [_a], barcode: 'ean-15'));
    final late = await vm.onRead(ScanRead(imeis: [_b], companion: _a));
    expect(late, isNull);
    expect(state().lines.single.imei2, _b);
  });

  test('штрихкод позже IMEI поправляет модель', () async {
    vm.setModel(_variant('iPhone 15'));
    await vm.onRead(ScanRead(imeis: [_a]));
    await vm.onRead(ScanRead(barcode: 'ean-a55', companion: _a));
    expect(state().lines.single.variant.productName, 'Galaxy A55');
  });

  test('ответ на новую модель не теряет второй IMEI', () async {
    await vm.onRead(ScanRead(imeis: [_a, _b]));
    expect(state().lines, isEmpty);
    vm.setModel(_variant('iPhone 15'));
    expect(state().lines.single.imei2, _b);
    expect(state().prompt, isNull);
  });

  test('штучный товар: каждый скан — плюс одна штука', () async {
    await vm.onRead(const ScanRead(barcode: 'ean-case'));
    await vm.onRead(const ScanRead(barcode: 'ean-case'));
    expect(state().lines.single.qty, 2);
  });

  test('повтор и несколько телефонов в кадре — ошибка, не дубль', () async {
    await vm.onRead(ScanRead(imeis: [_a], barcode: 'ean-15'));
    expect(await vm.onRead(ScanRead(imeis: [_a])), ScanFeedback.error);
    expect(await vm.onRead(ScanRead(imeis: [_a, _b, _c])), ScanFeedback.error);
    expect(state().count, 1);
  });

  test('список переживает смену точки, но не чужой магазин', () async {
    await vm.onRead(ScanRead(imeis: [_a], barcode: 'ean-15'));
    final place = (container.read(currentLocationProvider.notifier) as _Place)
      ..go(const WorkLocation(id: 'l2', orgId: 'org-1', name: 'Old Bishkek'));
    await container.pump();
    expect(state().count, 1);
    place.go(null);
    await container.pump();
    expect(state().count, 0);
  });

  group('товар вручную', () {
    GoodsProblem? problem({
      String name = 'iPhone 15',
      bool serial = true,
      String imei = '35 209900 176148 1',
      String imei2 = '',
      String price = '78900',
      String minPrice = '',
      bool known = false,
    }) => GoodsDraft.create(
      name: name,
      serial: serial,
      imei: imei,
      imei2: imei2,
      price: price,
      minPrice: minPrice,
      known: known,
    ).failureOrNull?.problem;

    test('телефону хватает названия, IMEI и цены', () {
      expect(problem(), isNull);
      expect(problem(serial: false, imei: ''), isNull);
      expect(problem(known: true, price: ''), isNull);
    });

    test('ошибка называет своё поле', () {
      expect(problem(name: ' '), GoodsProblem.name);
      expect(problem(imei: '352099001761482'), GoodsProblem.imei);
      expect(problem(imei2: _a.value), GoodsProblem.imei2);
      expect(problem(price: ''), GoodsProblem.price);
      expect(problem(minPrice: '80000'), GoodsProblem.minPrice);
    });

    test('IMEI разбивается как на коробке и не длиннее 15 цифр', () {
      TextEditingValue type(String text) =>
          const ImeiInputFormatter().formatEditUpdate(
            TextEditingValue.empty,
            TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            ),
          );
      expect(type('3520990017614819').text, '35 209900 176148 1');
      expect(type('352').text, '35 2');
      expect(type('352').selection.baseOffset, 4);
    });
  });
}
