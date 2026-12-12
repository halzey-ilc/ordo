import 'dart:typed_data';

import 'package:ordo/core/money/money.dart';
import 'package:ordo/features/spreadsheet/domain/workbook.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

/// Отчёт за период на листах A4: итоги сверху, под ними таблицы.
Future<Uint8List> encodeReportPdf({
  required String title,
  required List<(String, String)> summary,
  required List<ReportTable> tables,
  required ByteData regular,
  required ByteData bold,
}) {
  const ink = PdfColor.fromInt(0xFF0B4A45);
  const soft = PdfColor.fromInt(0xFFE1EEEA);
  final doc =
      Document(
        theme: ThemeData.withFont(
          base: Font.ttf(regular),
          bold: Font.ttf(bold),
        ),
      )..addPage(
        MultiPage(
          pageFormat: PdfPageFormat.a4,
          footer: (context) => Text(
            'Ordo · ${context.pageNumber}/${context.pagesCount}',
            style: const TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          build: (context) => [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: ink,
              ),
            ),
            SizedBox(height: 14),
            Row(
              children: [
                for (final (label, value) in summary)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                        Text(
                          value,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            for (final t in tables)
              if (t.rows.isNotEmpty) ...[
                SizedBox(height: 20),
                Text(
                  t.title,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                TableHelper.fromTextArray(
                  border: null,
                  headerDecoration: const BoxDecoration(color: soft),
                  headerStyle: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  cellStyle: const TextStyle(fontSize: 10),
                  columnWidths: {0: const FlexColumnWidth(3)},
                  headerAlignments: _right(t.header.length),
                  cellAlignments: _right(t.header.length),
                  headers: t.header,
                  data: [
                    for (final row in t.rows)
                      [
                        for (final cell in row)
                          if (cell is Money) cell.format() else '$cell',
                      ],
                  ],
                ),
              ],
          ],
        ),
      );
  return doc.save();
}

/// Первая колонка слева, числа справа.
Map<int, Alignment> _right(int count) => {
  0: Alignment.centerLeft,
  for (var i = 1; i < count; i++) i: Alignment.centerRight,
};
