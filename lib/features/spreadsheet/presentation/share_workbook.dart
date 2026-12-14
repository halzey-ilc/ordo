import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ordo/core/platform/share_bytes.dart';
import 'package:ordo/features/spreadsheet/data/spreadsheet_providers.dart';
import 'package:ordo/features/spreadsheet/domain/report_pdf.dart';
import 'package:ordo/features/spreadsheet/domain/workbook.dart';

/// Дата для имени файла.
String fileStamp() {
  final n = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${n.year}-${two(n.month)}-${two(n.day)}';
}

/// Тяжёлая сборка вне UI-потока. В браузере второго потока нет.
Future<T> runAside<T>(FutureOr<T> Function() work) =>
    compute((_) => work(), null, debugLabel: 'spreadsheet');

/// Книга Excel; для других файлов — свой [mimeType].
Future<void> shareWorkbook(
  List<int> bytes,
  String name, {
  String mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
}) => shareBytes(bytes, name, mimeType: mimeType);

/// Продажи периода в Excel. Собираем в отдельном isolate: за месяц это
/// тысячи строк, экран не должен замереть.
Future<void> shareSalesWorkbook(
  WidgetRef ref, {
  required DateTime from,
  required DateTime to,
  List<ReportTable> tables = const [],
}) async {
  final rows = await ref
      .read(spreadsheetServiceProvider)
      .saleRows(from, to: to);
  final bytes = await runAside(() => encodeSales(rows, tables: tables));
  await shareWorkbook(bytes, 'ordo-prodazhi-${fileStamp()}.xlsx');
}

/// Отчёт на печать. Шрифт берём из приложения: в PDF нет своей кириллицы.
Future<void> shareReportPdf({
  required String title,
  required List<(String, String)> summary,
  required List<ReportTable> tables,
}) async {
  final regular = await rootBundle.load('assets/fonts/onest/Onest-Regular.ttf');
  final bold = await rootBundle.load('assets/fonts/onest/Onest-SemiBold.ttf');
  final bytes = await runAside(
    () => encodeReportPdf(
      title: title,
      summary: summary,
      tables: tables,
      regular: regular,
      bold: bold,
    ),
  );
  await shareWorkbook(
    bytes,
    'ordo-otchet-${fileStamp()}.pdf',
    mimeType: 'application/pdf',
  );
}
