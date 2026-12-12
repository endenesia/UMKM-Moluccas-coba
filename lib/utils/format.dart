import 'package:intl/intl.dart';

final NumberFormat _rp =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
final NumberFormat _num = NumberFormat.decimalPattern('id_ID');

/// Rp 1.250.000
String rupiah(num? v) => _rp.format(v ?? 0);

/// 1.250.000 (tanpa simbol, untuk tabel laporan)
String angka(num? v) {
  final x = v ?? 0;
  if (x == x.roundToDouble()) return _num.format(x.round());
  return NumberFormat('#,##0.##', 'id_ID').format(x);
}

/// Parse input "1.250.000" / "1250000" / "1250000,5" menjadi double
double parseAngka(String s) {
  final t = s.trim().replaceAll('Rp', '').replaceAll(' ', '');
  if (t.isEmpty) return 0;
  String clean;
  if (t.contains(',')) {
    // format Indonesia: titik = ribuan, koma = desimal
    clean = t.replaceAll('.', '').replaceAll(',', '.');
  } else if ('.'.allMatches(t).length == 1 && t.split('.').last.length != 3) {
    // contoh "2.5" -> dianggap desimal
    clean = t;
  } else {
    clean = t.replaceAll('.', '');
  }
  return double.tryParse(clean) ?? 0;
}

/// Format tanggal penyimpanan database (yyyy-MM-dd)
String dbDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
DateTime parseDb(String s) => DateTime.parse(s);

/// 11 Des 2026
String tgl(String? dbStr) {
  if (dbStr == null || dbStr.isEmpty) return '-';
  return DateFormat('d MMM yyyy', 'id_ID').format(DateTime.parse(dbStr));
}

String tglPanjang(DateTime d) => DateFormat('d MMMM yyyy', 'id_ID').format(d);
String namaBulan(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);

enum JenisPeriode { mingguan, bulanan, tahunan, kustom }

/// Rentang tanggal laporan (inklusif)
class Periode {
  final DateTime mulai;
  final DateTime selesai;
  final JenisPeriode jenis;
  const Periode(this.mulai, this.selesai, this.jenis);

  factory Periode.bulan(DateTime d) => Periode(DateTime(d.year, d.month, 1),
      DateTime(d.year, d.month + 1, 0), JenisPeriode.bulanan);

  /// Minggu Senin s.d. Minggu yang memuat tanggal d
  factory Periode.minggu(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    final senin = day.subtract(Duration(days: day.weekday - 1));
    return Periode(senin, senin.add(const Duration(days: 6)),
        JenisPeriode.mingguan);
  }

  factory Periode.tahun(int y) =>
      Periode(DateTime(y, 1, 1), DateTime(y, 12, 31), JenisPeriode.tahunan);

  String get dari => dbDate(mulai);
  String get sampai => dbDate(selesai);

  Periode geser(int arah) {
    switch (jenis) {
      case JenisPeriode.mingguan:
        return Periode.minggu(mulai.add(Duration(days: 7 * arah)));
      case JenisPeriode.bulanan:
        return Periode.bulan(DateTime(mulai.year, mulai.month + arah, 1));
      case JenisPeriode.tahunan:
        return Periode.tahun(mulai.year + arah);
      case JenisPeriode.kustom:
        final len = selesai.difference(mulai).inDays + 1;
        return Periode(mulai.add(Duration(days: len * arah)),
            selesai.add(Duration(days: len * arah)), JenisPeriode.kustom);
    }
  }

  String get label {
    switch (jenis) {
      case JenisPeriode.bulanan:
        return namaBulan(mulai);
      case JenisPeriode.tahunan:
        return 'Tahun ${mulai.year}';
      case JenisPeriode.mingguan:
      case JenisPeriode.kustom:
        return '${DateFormat('d MMM', 'id_ID').format(mulai)} - ${DateFormat('d MMM yyyy', 'id_ID').format(selesai)}';
    }
  }

  /// Teks periode untuk kop laporan
  String get labelLaporan =>
      'Periode ${tglPanjang(mulai)} s.d. ${tglPanjang(selesai)}';
}
