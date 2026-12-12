import '../utils/format.dart';

enum RowStyle { normal, section, indent, subtotal, total }

class ReportColumn {
  final String title;
  final int flex;
  final bool numeric;
  const ReportColumn(this.title, {this.flex = 2, this.numeric = false});
}

class ReportRow {
  final List<Object?> cells;
  final RowStyle style;
  const ReportRow(this.cells, [this.style = RowStyle.normal]);
}

/// Struktur laporan yang sama dipakai untuk tampilan di aplikasi,
/// ekspor PDF, ekspor Word (.docx) dan ekspor Excel (.xlsx).
class ReportData {
  final String title;
  final String fileBase;
  final Periode periode;
  final Map<String, Object?> profil;
  final List<ReportColumn> columns;
  final List<ReportRow> rows;
  final List<String> notes;
  final bool landscape;

  ReportData({
    required this.title,
    required this.fileBase,
    required this.periode,
    required this.profil,
    required this.columns,
    required this.rows,
    this.notes = const [],
    this.landscape = false,
  });

  String get namaUsaha => (profil['nama_usaha'] as String?)?.trim().isNotEmpty == true
      ? profil['nama_usaha'] as String
      : 'UMKM';

  String get alamatUsaha {
    final a = [profil['alamat'], profil['kabupaten']]
        .whereType<String>()
        .where((e) => e.trim().isNotEmpty)
        .join(', ');
    return a.isEmpty ? 'Maluku' : '$a, Maluku';
  }

  /// Teks sel untuk PDF/Word/tampilan
  static String text(Object? v) {
    if (v == null) return '';
    if (v is num) return angka(v);
    return v.toString();
  }
}
