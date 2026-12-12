import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ordo/features/spreadsheet/data/spreadsheet_providers.dart';
import 'package:ordo/features/spreadsheet/domain/report_pdf.dart';
import 'package:ordo/features/spreadsheet/domain/workbook.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Дата для имени файла.
String fileStamp() {
  final n = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${n.year}-${two(n.month)}-${two(n.day)}';
}

/// Отдаёт файл в WhatsApp, Telegram, почту или «Файлы».
Future<void> shareWorkbook(
  List<int> bytes,
  String name, {
  String mimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
  );
}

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
  final bytes = await Isolate.run(() => encodeSales(rows, tables: tables));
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
  final bytes = await Isolate.run(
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
