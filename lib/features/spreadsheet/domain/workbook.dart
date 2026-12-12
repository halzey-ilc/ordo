import 'package:excel/excel.dart';
import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/stock/stock.dart';

/// Строка выгрузки остатков. Тот же формат принимает импорт: выгрузили,
/// дописали новые товары и количество, загрузили обратно.
@immutable
final class StockRow {
  const new({
    required this.product,
    required this.variant,
    required this.serial,
    required this.salePrice,
    required this.minPrice,
    required this.qty,
    this.barcode,
    this.sku,
    this.cost,
    this.imei,
    this.location,
  });

  final String product;
  final String variant;
  final bool serial;
  final Money salePrice;
  final Money minPrice;
  final int qty;
  final String? barcode;
  final String? sku;
  final Money? cost;

  /// У телефона — IMEI, одна строка на телефон.
  final String? imei;
  final String? location;
}

/// Строка выгрузки продаж: одна позиция чека.
@immutable
final class SaleRow {
  const new({
    required this.at,
    required this.receipt,
    required this.title,
    required this.qty,
    required this.total,
    required this.methods,
    this.imei,
    this.location,
    this.seller,
  });

  final DateTime at;
  final String receipt;
  final String title;
  final int qty;
  final Money total;
  final String methods;
  final String? imei;
  final String? location;
  final String? seller;
}

/// Колонки листа «Товары». Названия — для человека, импорт узнаёт их без
/// учёта регистра и по началу слова.
enum StockColumn {
  product('Товар'),
  variant('Вариант'),
  serial('IMEI-учёт'),
  barcode('Штрихкод'),
  sku('Артикул'),
  salePrice('Цена'),
  minPrice('Мин. цена'),
  qty('Количество'),
  cost('Закупка'),
  imei('IMEI'),
  location('Точка');

  new(this.title);

  final String title;
}

const stockSheetName = 'Товары';
const salesSheetName = 'Продажи';
const _yes = 'да';

CellValue? _text(String? v) => v == null || v.isEmpty ? null : TextCellValue(v);

CellValue _money(Money m) => m.amountMinor % m.currency.minorPerMajor == 0
    ? IntCellValue(m.amountMinor ~/ m.currency.minorPerMajor)
    : DoubleCellValue(m.amountMinor / m.currency.minorPerMajor);

Excel _book(String sheet) {
  final book = Excel.createExcel();
  final first = book.getDefaultSheet() ?? 'Sheet1';
  book
    ..rename(first, sheet)
    ..setDefaultSheet(sheet);
  return book;
}

/// Остатки в .xlsx. [withCost] — колонка закупки только для тех, кто её
/// видит. Пустой [rows] — шаблон для импорта.
List<int> encodeStock(List<StockRow> rows, {required bool withCost}) {
  final book = _book(stockSheetName);
  final sheet = book[stockSheetName];
  final columns = [
    for (final c in StockColumn.values)
      if (withCost || c != StockColumn.cost) c,
  ];
  sheet.appendRow([for (final c in columns) TextCellValue(c.title)]);
  for (final row in rows) {
    sheet.appendRow([
      for (final c in columns)
        switch (c) {
          StockColumn.product => TextCellValue(row.product),
          StockColumn.variant => _text(row.variant),
          StockColumn.serial => row.serial ? TextCellValue(_yes) : null,
          StockColumn.barcode => _text(row.barcode),
          StockColumn.sku => _text(row.sku),
          StockColumn.salePrice => _money(row.salePrice),
          StockColumn.minPrice => _money(row.minPrice),
          StockColumn.qty => IntCellValue(row.qty),
          StockColumn.cost => row.cost == null ? null : _money(row.cost!),
          StockColumn.imei => _text(row.imei),
          StockColumn.location => _text(row.location),
        },
    ]);
  }
  for (var i = 0; i < columns.length; i++) {
    sheet.setColumnWidth(i, columns[i] == StockColumn.product ? 32 : 14);
  }
  return book.encode()!;
}

String _two(int v) => v.toString().padLeft(2, '0');

/// Таблица отчёта для Excel и PDF: ячейка — строка, число или [Money].
typedef ReportTable = ({
  String title,
  List<String> header,
  List<List<Object>> rows,
});

/// Продажи в .xlsx: одна строка на позицию чека, итог внизу. [tables] —
/// сводки отдельными листами.
List<int> encodeSales(
  List<SaleRow> rows, {
  List<ReportTable> tables = const [],
}) {
  final book = _book(salesSheetName);
  final sheet = book[salesSheetName]
    ..appendRow([
      for (final t in [
        'Дата',
        'Чек',
        'Товар',
        'IMEI',
        'Кол-во',
        'Сумма',
        'Оплата',
        'Точка',
        'Продавец',
      ])
        TextCellValue(t),
    ]);
  var total = 0;
  Currency? currency;
  for (final r in rows) {
    final at = r.at.toLocal();
    total += r.total.amountMinor;
    currency ??= r.total.currency;
    sheet.appendRow([
      TextCellValue(
        '${at.year}-${_two(at.month)}-${_two(at.day)} '
        '${_two(at.hour)}:${_two(at.minute)}',
      ),
      TextCellValue(r.receipt),
      TextCellValue(r.title),
      _text(r.imei),
      IntCellValue(r.qty),
      _money(r.total),
      TextCellValue(r.methods),
      _text(r.location),
      _text(r.seller),
    ]);
  }
  if (currency != null) {
    sheet.appendRow([
      TextCellValue('Итого'),
      null,
      null,
      null,
      null,
      _money(Money(total, currency)),
    ]);
  }
  sheet
    ..setColumnWidth(0, 17)
    ..setColumnWidth(2, 32)
    ..setColumnWidth(3, 17);
  for (final t in tables) {
    final page = book[t.title]
      ..setColumnWidth(0, 32)
      ..appendRow([for (final h in t.header) TextCellValue(h)]);
    for (final row in t.rows) {
      page.appendRow([
        for (final cell in row)
          switch (cell) {
            final Money m => _money(m),
            final int n => IntCellValue(n),
            _ => TextCellValue('$cell'),
          },
      ]);
    }
  }
  return book.encode()!;
}

// -------------------------------------------------------------------------
// Импорт
// -------------------------------------------------------------------------

/// Строка импорта после разбора. Ошибочные строки не теряются: их видно
/// в предпросмотре с номером строки.
@immutable
final class ImportRow {
  const new({
    required this.line,
    required this.product,
    required this.variant,
    required this.serial,
    required this.qty,
    this.salePrice,
    this.minPrice,
    this.barcode,
    this.sku,
    this.cost,
    this.imei,
  });

  /// Номер строки в файле, с 1 (заголовок — строка 1).
  final int line;
  final String product;
  final String variant;
  final bool serial;
  final int qty;
  final Money? salePrice;
  final Money? minPrice;
  final String? barcode;
  final String? sku;
  final Money? cost;
  final Imei? imei;

  /// Ключ варианта внутри файла: товар + вариант без регистра.
  String get key => '${product.toLowerCase()}|${variant.toLowerCase()}';
}

enum ImportIssue {
  noProduct,
  badPrice,
  badQty,
  badImei,
  duplicateImei,
  newVariantOfExisting,
}

@immutable
final class ImportError {
  const new(this.line, this.issue);

  final int line;
  final ImportIssue issue;
}

/// Ошибка формата файла: не .xlsx или нет колонки «Товар».
enum ImportFormatError { notXlsx, noProductColumn }

@immutable
final class ImportSheet {
  const new({required this.rows, required this.errors});

  final List<ImportRow> rows;
  final List<ImportError> errors;
}

String _cell(Data? d) => switch (d?.value) {
  null => '',
  IntCellValue(:final value) => '$value',
  DoubleCellValue(:final value) =>
    value == value.roundToDouble() ? '${value.toInt()}' : '$value',
  final v => v.toString(),
}.trim();

/// Сумма из ячейки: «67 990», «67990,50», 67990. `null` — пусто,
/// [_bad] — не число.
Money? _parseMoney(String s, Currency currency) {
  if (s.isEmpty) return null;
  final clean = s
      .replaceAll(RegExp(r'[\s ]|сом|с\.|KGS', caseSensitive: false), '')
      .replaceAll(',', '.');
  final v = double.tryParse(clean);
  if (v == null || v < 0) return _bad;
  return Money((v * currency.minorPerMajor).round(), currency);
}

const _bad = Money(-1, Currency.kgs);

StockColumn? _column(String header) {
  final h = header.toLowerCase().trim();
  if (h.isEmpty) return null;
  // Сначала точные совпадения: «IMEI» и «IMEI-учёт» начинаются одинаково.
  for (final c in StockColumn.values) {
    if (c.title.toLowerCase() == h) return c;
  }
  if (h.startsWith('мин')) return StockColumn.minPrice;
  if (h.startsWith('imei') && h.contains('уч')) return StockColumn.serial;
  if (h.startsWith('imei')) return StockColumn.imei;
  if (h.startsWith('цен') || h.startsWith('розн')) return StockColumn.salePrice;
  if (h.startsWith('кол') || h.startsWith('остат')) return StockColumn.qty;
  if (h.startsWith('закуп') || h.startsWith('себест')) return StockColumn.cost;
  if (h.startsWith('штрих') || h == 'ean') return StockColumn.barcode;
  if (h.startsWith('арт')) return StockColumn.sku;
  if (h.startsWith('вар') || h.startsWith('модиф')) return StockColumn.variant;
  if (h.startsWith('товар') || h.startsWith('наимен') || h == 'название') {
    return StockColumn.product;
  }
  return null;
}

/// Разбирает первый лист .xlsx: первая строка — заголовки.
({ImportSheet? sheet, ImportFormatError? error}) parseImport(
  List<int> bytes, {
  Currency currency = Currency.kgs,
}) {
  final Excel book;
  try {
    book = Excel.decodeBytes(bytes);
  } on Object {
    return (sheet: null, error: ImportFormatError.notXlsx);
  }
  final table =
      book.tables[stockSheetName] ??
      (book.tables.isEmpty ? null : book.tables.values.first);
  final rows = table?.rows ?? const <List<Data?>>[];
  if (rows.isEmpty) {
    return (sheet: null, error: ImportFormatError.noProductColumn);
  }
  final map = <StockColumn, int>{};
  for (final (i, cell) in rows.first.indexed) {
    final c = _column(_cell(cell));
    if (c != null) map.putIfAbsent(c, () => i);
  }
  if (!map.containsKey(StockColumn.product)) {
    return (sheet: null, error: ImportFormatError.noProductColumn);
  }

  final result = <ImportRow>[];
  final errors = <ImportError>[];
  final imeis = <String>{};
  for (var r = 1; r < rows.length; r++) {
    final row = rows[r];
    String get(StockColumn c) {
      final i = map[c];
      return i == null || i >= row.length ? '' : _cell(row[i]);
    }

    final line = r + 1;
    final product = get(StockColumn.product);
    final values = [for (final c in map.keys) get(c)];
    if (values.every((v) => v.isEmpty)) continue;
    if (product.isEmpty) {
      errors.add(ImportError(line, ImportIssue.noProduct));
      continue;
    }
    final sale = _parseMoney(get(StockColumn.salePrice), currency);
    final min = _parseMoney(get(StockColumn.minPrice), currency);
    final cost = _parseMoney(get(StockColumn.cost), currency);
    if (identical(sale, _bad) ||
        identical(min, _bad) ||
        identical(cost, _bad)) {
      errors.add(ImportError(line, ImportIssue.badPrice));
      continue;
    }
    final qtyText = get(StockColumn.qty);
    final qty = qtyText.isEmpty ? 0 : int.tryParse(qtyText);
    if (qty == null || qty < 0) {
      errors.add(ImportError(line, ImportIssue.badQty));
      continue;
    }
    final imeiText = get(StockColumn.imei).replaceAll(RegExp(r'[\s\-]'), '');
    Imei? imei;
    if (imeiText.isNotEmpty) {
      imei = Imei.parse(imeiText).valueOrNull;
      if (imei == null) {
        errors.add(ImportError(line, ImportIssue.badImei));
        continue;
      }
      if (!imeis.add(imei.value)) {
        errors.add(ImportError(line, ImportIssue.duplicateImei));
        continue;
      }
    }
    final serialMark = get(StockColumn.serial).toLowerCase();
    result.add(
      ImportRow(
        line: line,
        product: product,
        variant: get(StockColumn.variant),
        serial:
            imei != null ||
            serialMark == _yes ||
            serialMark == 'yes' ||
            serialMark == '1' ||
            serialMark == '+',
        qty: imei != null ? 1 : qty,
        salePrice: sale,
        minPrice: min,
        barcode: get(StockColumn.barcode).isEmpty
            ? null
            : get(StockColumn.barcode),
        sku: get(StockColumn.sku).isEmpty ? null : get(StockColumn.sku),
        cost: cost,
        imei: imei,
      ),
    );
  }
  return (sheet: ImportSheet(rows: result, errors: errors), error: null);
}
