import 'dart:typed_data';

import 'package:excel/excel.dart';

import '../utils/format.dart';
import 'report_data.dart';

/// Membuat file Microsoft Excel (.xlsx) dari ReportData.
/// Angka disimpan sebagai angka (bukan teks) sehingga bisa dijumlah ulang di Excel.
Uint8List buildXlsx(ReportData r) {
  final excel = Excel.createExcel();
  final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
  const name = 'Laporan';
  excel.rename(defaultSheet, name);
  final sh = excel[name];

  final blue = ExcelColor.fromHexString('#315B8C');
  final cream = ExcelColor.fromHexString('#F5EBDD');
  final soft = ExcelColor.fromHexString('#E6EDF5');
  final brown = ExcelColor.fromHexString('#413333');
  final white = ExcelColor.fromHexString('#FFFFFF');
  final n = r.columns.length;

  CellIndex ix(int c, int row) => CellIndex.indexByColumnRow(columnIndex: c, rowIndex: row);

  void mergedText(int row, String text, CellStyle style) {
    sh.merge(ix(0, row), ix(n - 1, row), customValue: TextCellValue(text));
    sh.updateCell(ix(0, row), TextCellValue(text), cellStyle: style);
  }

  mergedText(0, r.namaUsaha.toUpperCase(),
      CellStyle(bold: true, fontSize: 14, fontColorHex: blue, horizontalAlign: HorizontalAlign.Center));
  mergedText(1, r.alamatUsaha, CellStyle(fontSize: 10, horizontalAlign: HorizontalAlign.Center));
  mergedText(2, r.title.toUpperCase(),
      CellStyle(bold: true, fontSize: 12, fontColorHex: brown, horizontalAlign: HorizontalAlign.Center));
  mergedText(3, r.periode.labelLaporan, CellStyle(fontSize: 10, horizontalAlign: HorizontalAlign.Center));

  var row = 5;
  for (var c = 0; c < n; c++) {
    final col = r.columns[c];
    sh.updateCell(
      ix(c, row),
      TextCellValue(col.title),
      cellStyle: CellStyle(
        bold: true,
        fontColorHex: white,
        backgroundColorHex: blue,
        horizontalAlign: col.numeric ? HorizontalAlign.Right : HorizontalAlign.Left,
      ),
    );
    sh.setColumnWidth(c, (col.flex * 6.5).clamp(6, 48).toDouble());
  }
  row++;

  for (final rr in r.rows) {
    final bold = rr.style != RowStyle.normal && rr.style != RowStyle.indent;
    ExcelColor bg = ExcelColor.none;
    if (rr.style == RowStyle.section) bg = cream;
    if (rr.style == RowStyle.total) bg = soft;
    for (var c = 0; c < n; c++) {
      final v = c < rr.cells.length ? rr.cells[c] : null;
      CellValue? cv;
      if (v is int) {
        cv = IntCellValue(v);
      } else if (v is num) {
        cv = DoubleCellValue(v.toDouble());
      } else if (v != null) {
        cv = TextCellValue(v.toString());
      }
      sh.updateCell(
        ix(c, row),
        cv,
        cellStyle: CellStyle(
          bold: bold,
          backgroundColorHex: bg,
          horizontalAlign: r.columns[c].numeric ? HorizontalAlign.Right : HorizontalAlign.Left,
          numberFormat: v is num ? NumFormat.standard_3 : NumFormat.standard_0,
        ),
      );
    }
    row++;
  }

  if (r.notes.isNotEmpty) {
    row++;
    sh.updateCell(ix(0, row++), TextCellValue('Catatan:'), cellStyle: CellStyle(bold: true));
    for (final note in r.notes) {
      sh.updateCell(ix(0, row++), TextCellValue('- $note'));
    }
  }
  row++;
  sh.updateCell(ix(0, row), TextCellValue('Dicetak: ${tglPanjang(DateTime.now())} - aplikasi UMKM Moluccas'),
      cellStyle: CellStyle(italic: true, fontSize: 9));

  excel.setDefaultSheet(name);
  final List<int>? bytes = excel.encode();
  return Uint8List.fromList(bytes ?? const <int>[]);
}
