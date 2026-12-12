import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../utils/format.dart';
import 'export_pdf.dart' show kotaTtd;
import 'report_data.dart';

/// Membuat file Microsoft Word (.docx) langsung dari ReportData
/// (format Office Open XML, tanpa layanan eksternal).
Uint8List buildDocx(ReportData r) {
  final pageW = r.landscape ? 16838 : 11906;
  final pageH = r.landscape ? 11906 : 16838;
  const margin = 1000;
  final usable = pageW - 2 * margin;
  final totalFlex = r.columns.fold<int>(0, (a, c) => a + c.flex);
  final widths = [for (final c in r.columns) (usable * c.flex / totalFlex).floor()];
  final sz = r.columns.length > 7 ? 15 : 18; // setengah-poin (7.5pt / 9pt)

  final b = StringBuffer();
  b.write('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>');

  // Kop
  b.write(_p(r.namaUsaha.toUpperCase(), bold: true, size: 30, color: '315B8C', align: 'center'));
  b.write(_p(r.alamatUsaha, size: 18, color: '413333', align: 'center'));
  b.write('<w:p><w:pPr><w:pBdr><w:bottom w:val="single" w:sz="18" w:space="1" w:color="F2765E"/></w:pBdr></w:pPr></w:p>');
  b.write(_p(r.title.toUpperCase(), bold: true, size: 26, color: '413333', align: 'center', before: 160));
  b.write(_p(r.periode.labelLaporan, size: 18, color: '413333', align: 'center', after: 160));

  // Tabel
  b.write('<w:tbl><w:tblPr><w:tblW w:w="$usable" w:type="dxa"/>'
      '<w:tblBorders>'
      '<w:top w:val="single" w:sz="4" w:color="D9CBB5"/><w:left w:val="single" w:sz="4" w:color="D9CBB5"/>'
      '<w:bottom w:val="single" w:sz="4" w:color="D9CBB5"/><w:right w:val="single" w:sz="4" w:color="D9CBB5"/>'
      '<w:insideH w:val="single" w:sz="4" w:color="D9CBB5"/><w:insideV w:val="single" w:sz="4" w:color="D9CBB5"/>'
      '</w:tblBorders><w:tblLayout w:type="fixed"/><w:tblCellMar><w:left w:w="70" w:type="dxa"/><w:right w:w="70" w:type="dxa"/></w:tblCellMar>'
      '</w:tblPr><w:tblGrid>');
  for (final w in widths) {
    b.write('<w:gridCol w:w="$w"/>');
  }
  b.write('</w:tblGrid>');

  // Baris judul kolom (diulang tiap halaman)
  b.write('<w:tr><w:trPr><w:tblHeader/></w:trPr>');
  for (var i = 0; i < r.columns.length; i++) {
    final c = r.columns[i];
    b.write(_tc(c.title, widths[i], fill: '315B8C', color: 'FFFFFF', bold: true, size: sz,
        align: c.numeric ? 'right' : 'left'));
  }
  b.write('</w:tr>');

  for (final row in r.rows) {
    final bold = row.style != RowStyle.normal && row.style != RowStyle.indent;
    String? fill;
    if (row.style == RowStyle.section) fill = 'F5EBDD';
    if (row.style == RowStyle.total) fill = 'E6EDF5';
    b.write('<w:tr><w:trPr><w:cantSplit/></w:trPr>');
    for (var i = 0; i < r.columns.length; i++) {
      final c = r.columns[i];
      final v = i < row.cells.length ? row.cells[i] : null;
      b.write(_tc(ReportData.text(v), widths[i],
          fill: fill, color: '413333', bold: bold, size: sz, align: c.numeric ? 'right' : 'left'));
    }
    b.write('</w:tr>');
  }
  b.write('</w:tbl>');

  // Catatan
  if (r.notes.isNotEmpty) {
    b.write(_p('Catatan:', bold: true, size: 17, before: 200));
    for (final n in r.notes) {
      b.write(_p('- $n', size: 16));
    }
  }

  // Tanda tangan
  final pemilik = (r.profil['pemilik'] as String?)?.isNotEmpty == true
      ? r.profil['pemilik'] as String
      : '(.................................)';
  b.write(_p('${kotaTtd(r.profil)}, ${tglPanjang(DateTime.now())}', size: 18, align: 'right', before: 400));
  b.write(_p('Pemilik Usaha', size: 18, align: 'right', after: 900));
  b.write(_p(pemilik, size: 18, align: 'right', bold: true));
  b.write(_p('Dibuat dengan aplikasi UMKM Moluccas', size: 14, color: '8A7F7F', align: 'left', before: 300));

  b.write('<w:sectPr><w:pgSz w:w="$pageW" w:h="$pageH"${r.landscape ? ' w:orient="landscape"' : ''}/>'
      '<w:pgMar w:top="$margin" w:right="$margin" w:bottom="$margin" w:left="$margin" w:header="500" w:footer="500" w:gutter="0"/>'
      '</w:sectPr></w:body></w:document>');

  const contentTypes = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
      '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
      '</Types>';
  const rels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
      '</Relationships>';
  const docRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>';
  const styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
      '<w:docDefaults><w:rPrDefault><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri" w:cs="Calibri"/>'
      '<w:sz w:val="20"/><w:lang w:val="id-ID"/></w:rPr></w:rPrDefault>'
      '<w:pPrDefault><w:pPr><w:spacing w:after="0" w:line="252" w:lineRule="auto"/></w:pPr></w:pPrDefault>'
      '</w:docDefaults></w:styles>';

  final archive = Archive();
  void add(String name, String content) {
    final bytes = utf8.encode(content);
    archive.addFile(ArchiveFile(name, bytes.length, bytes));
  }

  add('[Content_Types].xml', contentTypes);
  add('_rels/.rels', rels);
  add('word/_rels/document.xml.rels', docRels);
  add('word/document.xml', b.toString());
  add('word/styles.xml', styles);
  // Ditulis agar kompatibel dengan package archive versi 3.x maupun 4.x
  final List<int>? zipped = ZipEncoder().encode(archive);
  return Uint8List.fromList(zipped ?? const <int>[]);
}

String _esc(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _run(String text, {bool bold = false, int size = 20, String color = '413333'}) =>
    '<w:r><w:rPr>${bold ? '<w:b/>' : ''}<w:color w:val="$color"/><w:sz w:val="$size"/></w:rPr>'
    '<w:t xml:space="preserve">${_esc(text)}</w:t></w:r>';

String _p(String text,
        {bool bold = false,
        int size = 20,
        String color = '413333',
        String align = 'left',
        int before = 0,
        int after = 0}) =>
    '<w:p><w:pPr><w:spacing w:before="$before" w:after="$after"/><w:jc w:val="$align"/></w:pPr>'
    '${_run(text, bold: bold, size: size, color: color)}</w:p>';

String _tc(String text, int width,
        {String? fill, String color = '413333', bool bold = false, int size = 18, String align = 'left'}) =>
    '<w:tc><w:tcPr><w:tcW w:w="$width" w:type="dxa"/>'
    '${fill != null ? '<w:shd w:val="clear" w:color="auto" w:fill="$fill"/>' : ''}'
    '<w:vAlign w:val="center"/></w:tcPr>'
    '<w:p><w:pPr><w:spacing w:before="30" w:after="30"/><w:jc w:val="$align"/></w:pPr>'
    '${_run(text, bold: bold, size: size, color: color)}</w:p></w:tc>';
