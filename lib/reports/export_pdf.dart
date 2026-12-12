import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../utils/format.dart';
import 'report_data.dart';

final _blue = PdfColor.fromHex('#315B8C');
final _cream = PdfColor.fromHex('#F5EBDD');
final _coral = PdfColor.fromHex('#F2765E');
final _brown = PdfColor.fromHex('#413333');
final _line = PdfColor.fromHex('#D9CBB5');

String kotaTtd(Map<String, Object?> profil) {
  var k = (profil['kabupaten'] as String?)?.trim() ?? '';
  k = k.replaceFirst(RegExp(r'^(Kota|Kabupaten|Kab\.)\s+', caseSensitive: false), '');
  return k.isEmpty ? 'Ambon' : k;
}

Future<Uint8List> buildPdf(ReportData r) async {
  final doc = pw.Document(title: r.title, author: r.namaUsaha, creator: 'UMKM Moluccas');
  final fmt = r.landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;
  final small = r.columns.length > 7;
  final fs = small ? 7.5 : 9.0;

  pw.Widget cell(Object? v, ReportColumn c, RowStyle s, {bool header = false}) {
    final bold = header || s == RowStyle.section || s == RowStyle.subtotal || s == RowStyle.total;
    PdfColor? bg;
    if (header) bg = _blue;
    if (s == RowStyle.section) bg = _cream;
    if (s == RowStyle.total) bg = PdfColor.fromHex('#E6EDF5');
    return pw.Container(
      color: bg,
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3.5),
      child: pw.Text(
        header ? c.title : ReportData.text(v),
        textAlign: c.numeric ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontSize: fs,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: header ? PdfColors.white : _brown,
        ),
      ),
    );
  }

  final table = pw.Table(
    border: pw.TableBorder.all(color: _line, width: 0.5),
    columnWidths: {
      for (var i = 0; i < r.columns.length; i++) i: pw.FlexColumnWidth(r.columns[i].flex.toDouble())
    },
    children: [
      pw.TableRow(
        repeat: true,
        children: [for (final c in r.columns) cell(null, c, RowStyle.normal, header: true)],
      ),
      for (final row in r.rows)
        pw.TableRow(children: [
          for (var i = 0; i < r.columns.length; i++)
            cell(i < row.cells.length ? row.cells[i] : null, r.columns[i], row.style)
        ]),
    ],
  );

  doc.addPage(pw.MultiPage(
    pageFormat: fmt,
    margin: const pw.EdgeInsets.fromLTRB(32, 28, 32, 28),
    footer: (ctx) => pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Dibuat dengan aplikasi UMKM Moluccas',
            style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
        pw.Text('Halaman ${ctx.pageNumber} dari ${ctx.pagesCount}',
            style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
      ],
    ),
    build: (ctx) => [
      // Kop laporan
      pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: _blue,
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw.Row(children: [
          pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(r.namaUsaha.toUpperCase(),
                  style: pw.TextStyle(
                      color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 2),
              pw.Text(r.alamatUsaha,
                  style: const pw.TextStyle(color: PdfColors.white, fontSize: 8.5)),
            ]),
          ),
          pw.Container(width: 6, height: 36, color: _coral),
        ]),
      ),
      pw.SizedBox(height: 12),
      pw.Center(
        child: pw.Text(r.title.toUpperCase(),
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _brown)),
      ),
      pw.Center(
        child: pw.Text(r.periode.labelLaporan,
            style: pw.TextStyle(fontSize: 9, color: _brown)),
      ),
      pw.SizedBox(height: 10),
      table,
      if (r.notes.isNotEmpty) ...[
        pw.SizedBox(height: 10),
        pw.Text('Catatan:', style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
        for (final n in r.notes) pw.Bullet(text: n, style: const pw.TextStyle(fontSize: 8)),
      ],
      pw.SizedBox(height: 24),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.end, children: [
        pw.Column(children: [
          pw.Text('${kotaTtd(r.profil)}, ${tglPanjang(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 9)),
          pw.Text('Pemilik Usaha', style: const pw.TextStyle(fontSize: 9)),
          pw.SizedBox(height: 44),
          pw.Text(
              (r.profil['pemilik'] as String?)?.isNotEmpty == true
                  ? r.profil['pemilik'] as String
                  : '(.................................)',
              style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        ]),
      ]),
    ],
  ));
  return doc.save();
}
