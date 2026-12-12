import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/spreadsheet/domain/report_pdf.dart';
import 'package:ordo/features/spreadsheet/domain/workbook.dart';

Money _som(int v) => Money.major(v, Currency.kgs);

List<int> _sheet(List<List<Object?>> rows) {
  final book = Excel.createExcel();
  final sheet = book[book.getDefaultSheet()!];
  for (final r in rows) {
    sheet.appendRow([
      for (final v in r)
        switch (v) {
          null => null,
          final int i => IntCellValue(i),
          final double d => DoubleCellValue(d),
          final Object o => TextCellValue('$o'),
        },
    ]);
  }
  return book.encode()!;
}

void main() {
  test('выгрузка остатков читается импортом обратно', () {
    final bytes = encodeStock([
      StockRow(
        product: 'Чехол',
        variant: 'Прозрачный',
        serial: false,
        salePrice: _som(900),
        minPrice: _som(500),
        qty: 25,
        barcode: '4600000000017',
        cost: _som(300),
      ),
      StockRow(
        product: 'iPhone 15',
        variant: '128 ГБ',
        serial: true,
        salePrice: _som(67990),
        minPrice: _som(65000),
        qty: 1,
        imei: '352099001761481',
      ),
    ], withCost: true);
    final parsed = parseImport(bytes);
    expect(parsed.error, isNull);
    final rows = parsed.sheet!.rows;
    expect(rows, hasLength(2));
    expect(rows[0].product, 'Чехол');
    expect(rows[0].qty, 25);
    expect(rows[0].salePrice, _som(900));
    expect(rows[0].cost, _som(300));
    expect(rows[0].barcode, '4600000000017');
    expect(rows[0].serial, isFalse);
    expect(rows[1].serial, isTrue);
    expect(rows[1].imei?.value, '352099001761481');
    expect(rows[1].qty, 1);
  });

  test('чужая таблица: другие заголовки, суммы текстом, ошибки по строкам', () {
    final bytes = _sheet([
      ['Наименование', 'Розничная цена', 'Остаток', 'IMEI', 'Себестоимость'],
      ['Зарядка 20W', '1 250,50', 10, null, 600],
      ['Galaxy A55', 35000, null, '356938035643809', null],
      [null, 100, 1, null, null],
      ['Кабель', 'дорого', 1, null, null],
      ['Наушники', 900, -2, null, null],
      ['Galaxy A55', 35000, null, '356938035643809', null],
      ['Redmi', 15000, null, '12345', null],
      [null, null, null, null, null],
    ]);
    final sheet = parseImport(bytes).sheet!;
    expect(sheet.rows.map((r) => r.product), ['Зарядка 20W', 'Galaxy A55']);
    expect(sheet.rows[0].salePrice, const Money(125050, Currency.kgs));
    expect(sheet.rows[0].cost, _som(600));
    expect(sheet.rows[1].serial, isTrue);
    expect(sheet.errors.map((e) => (e.line, e.issue)), [
      (4, ImportIssue.noProduct),
      (5, ImportIssue.badPrice),
      (6, ImportIssue.badQty),
      (7, ImportIssue.duplicateImei),
      (8, ImportIssue.badImei),
    ]);
  });

  test('без колонки «Товар» и не Excel — понятная ошибка', () {
    expect(
      parseImport(
        _sheet([
          ['Цена', 'Количество'],
          [1, 2],
        ]),
      ).error,
      ImportFormatError.noProductColumn,
    );
    expect(parseImport([1, 2, 3]).error, ImportFormatError.notXlsx);
  });

  test('продажи: итог внизу', () {
    final bytes = encodeSales([
      SaleRow(
        at: DateTime.utc(2026, 12, 5, 10),
        receipt: 'AB12CD34',
        title: 'Чехол',
        qty: 2,
        total: _som(1800),
        methods: 'cash',
      ),
      SaleRow(
        at: DateTime.utc(2026, 12, 5, 11),
        receipt: 'EF56GH78',
        title: 'iPhone 15',
        qty: 1,
        total: _som(67990),
        methods: 'mbank',
      ),
    ]);
    final rows = Excel.decodeBytes(bytes).tables[salesSheetName]!.rows;
    expect(rows, hasLength(4));
    expect(rows.last.first?.value.toString(), 'Итого');
    expect(rows.last[5]?.value, const IntCellValue(69790));
  });

  final tables = <ReportTable>[
    (
      title: 'Продавцы',
      header: ['Название', 'Чеков', 'Сумма'],
      rows: [
        ['Айбек', 3, _som(1800)],
      ],
    ),
  ];

  test('отчёт: сводки отдельными листами', () {
    final book = Excel.decodeBytes(encodeSales(const [], tables: tables));
    expect(book.tables.keys, [salesSheetName, 'Продавцы']);
    final row = book.tables['Продавцы']!.rows.last;
    expect(row[1]?.value, const IntCellValue(3));
    expect(row[2]?.value, const IntCellValue(1800));
  });

  test('отчёт PDF собирается с кириллицей', () async {
    ByteData font(String name) => ByteData.sublistView(
      File('assets/fonts/onest/Onest-$name.ttf').readAsBytesSync(),
    );
    final bytes = await encodeReportPdf(
      title: 'Отчёты · Неделя',
      summary: [('Выручка', _som(1800).format())],
      tables: tables,
      regular: font('Regular'),
      bold: font('SemiBold'),
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    final out = Platform.environment['PDF_OUT'];
    if (out != null) File(out).writeAsBytesSync(bytes);
  });
}
