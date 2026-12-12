import '../db/database.dart';
import '../utils/format.dart';
import 'report_data.dart';

/// Hasil perhitungan laba rugi satu periode.
/// Alur: Buku Kas (pemasukan/pengeluaran) + Buku Piutang (penjualan kredit)
///       + Buku Utang (pembelian/biaya kredit) + Buku Stok (persediaan)
///       ==> Laporan Laba Rugi
class LabaRugi {
  final Map<String, double> pendapatanTunai;
  final double penjualanKredit;
  final double persediaanAwal;
  final double pembelianTunai;
  final double pembelianKredit;
  final double persediaanAkhir;
  final Map<String, double> bebanTunai;
  final double bebanKredit;

  LabaRugi({
    required this.pendapatanTunai,
    required this.penjualanKredit,
    required this.persediaanAwal,
    required this.pembelianTunai,
    required this.pembelianKredit,
    required this.persediaanAkhir,
    required this.bebanTunai,
    required this.bebanKredit,
  });

  double get totalPendapatan =>
      pendapatanTunai.values.fold(0.0, (a, b) => a + b) + penjualanKredit;
  double get totalPembelian => pembelianTunai + pembelianKredit;
  double get hpp {
    final h = persediaanAwal + totalPembelian - persediaanAkhir;
    return h < 0 ? 0 : h;
  }

  double get labaKotor => totalPendapatan - hpp;
  double get totalBeban => bebanTunai.values.fold(0.0, (a, b) => a + b) + bebanKredit;
  double get labaBersih => labaKotor - totalBeban;

  /// Total biaya (HPP + beban) untuk grafik rekap
  double get totalBiaya => hpp + totalBeban;
}

Future<LabaRugi> hitungLabaRugi(Periode p) async {
  final pend = <String, double>{};
  for (final k in Kategori.pendapatan) {
    pend[k] = await AppDb.totalKas(jenis: 'MASUK', dari: p.dari, sampai: p.sampai, kategori: [k]);
  }
  final beban = <String, double>{};
  for (final k in Kategori.beban) {
    beban[k] = await AppDb.totalKas(jenis: 'KELUAR', dari: p.dari, sampai: p.sampai, kategori: [k]);
  }
  return LabaRugi(
    pendapatanTunai: pend,
    penjualanKredit: await AppDb.totalUtangPiutangBaru('piutang', p.dari, p.sampai),
    persediaanAwal: await AppDb.nilaiPersediaan(sebelum: p.dari),
    pembelianTunai: await AppDb.totalKas(
        jenis: 'KELUAR', dari: p.dari, sampai: p.sampai, kategori: [Kategori.bahanBaku]),
    pembelianKredit: await AppDb.totalUtangPiutangBaru('utang', p.dari, p.sampai,
        jenis: JenisUtang.pembelian),
    persediaanAkhir: await AppDb.nilaiPersediaan(sampai: p.sampai),
    bebanTunai: beban,
    bebanKredit: await AppDb.totalUtangPiutangBaru('utang', p.dari, p.sampai,
        jenis: JenisUtang.biaya),
  );
}

enum JenisLaporan {
  labaRugi('Laporan Laba Rugi', 'Pendapatan dikurangi HPP dan beban = laba/rugi bersih', 'Laporan_Laba_Rugi'),
  operasional('Laporan Operasional', 'Arus kas masuk/keluar per kategori, saldo kas & indikator usaha', 'Laporan_Operasional'),
  kasUmum('Buku Kas Umum', 'Semua pemasukan & pengeluaran kas beserta saldo berjalan', 'Buku_Kas_Umum'),
  kasMasuk('Buku Kas Pemasukan', 'Buku pembantu: daftar seluruh pemasukan kas', 'Buku_Kas_Pemasukan'),
  kasKeluar('Buku Kas Pengeluaran', 'Buku pembantu: daftar seluruh pengeluaran kas', 'Buku_Kas_Pengeluaran'),
  piutang('Buku Piutang', 'Tagihan pelanggan: jumlah, sudah dibayar, sisa & status', 'Buku_Piutang'),
  utang('Buku Utang', 'Utang ke supplier/pinjaman: jumlah, dibayar, sisa & status', 'Buku_Utang'),
  stok('Buku Stok dan Persediaan', 'Stok awal, masuk, keluar, stok akhir & nilai persediaan', 'Buku_Stok_Persediaan');

  final String judul;
  final String deskripsi;
  final String file;
  const JenisLaporan(this.judul, this.deskripsi, this.file);
}

Future<ReportData> buatLaporan(JenisLaporan j, Periode p) async {
  switch (j) {
    case JenisLaporan.labaRugi:
      return _labaRugi(p);
    case JenisLaporan.operasional:
      return _operasional(p);
    case JenisLaporan.kasUmum:
      return _kasUmum(p);
    case JenisLaporan.kasMasuk:
      return _bukuKas(p, 'MASUK');
    case JenisLaporan.kasKeluar:
      return _bukuKas(p, 'KELUAR');
    case JenisLaporan.piutang:
      return _utangPiutang(p, 'piutang');
    case JenisLaporan.utang:
      return _utangPiutang(p, 'utang');
    case JenisLaporan.stok:
      return _stok(p);
  }
}

String _fileName(JenisLaporan j, Periode p) => '${j.file}_${p.dari}_sd_${p.sampai}';

// ---------------------------------------------------------------------------
Future<ReportData> _labaRugi(Periode p) async {
  final lr = await hitungLabaRugi(p);
  final rows = <ReportRow>[
    const ReportRow(['PENDAPATAN', null, null], RowStyle.section),
    for (final e in lr.pendapatanTunai.entries)
      ReportRow(['   ${e.key}', e.value, null], RowStyle.indent),
    ReportRow(['   Penjualan Kredit (dari Buku Piutang)', lr.penjualanKredit, null], RowStyle.indent),
    ReportRow(['Total Pendapatan', null, lr.totalPendapatan], RowStyle.subtotal),
    const ReportRow(['HARGA POKOK PENJUALAN (HPP)', null, null], RowStyle.section),
    ReportRow(['   Persediaan Awal (Buku Stok)', lr.persediaanAwal, null], RowStyle.indent),
    ReportRow(['   Pembelian Bahan Baku/Stok Tunai', lr.pembelianTunai, null], RowStyle.indent),
    ReportRow(['   Pembelian Bahan Baku/Stok Kredit (Buku Utang)', lr.pembelianKredit, null], RowStyle.indent),
    ReportRow(['   Persediaan Akhir (Buku Stok)', -lr.persediaanAkhir, null], RowStyle.indent),
    ReportRow(['Total Harga Pokok Penjualan', null, lr.hpp], RowStyle.subtotal),
    ReportRow(['LABA KOTOR', null, lr.labaKotor], RowStyle.total),
    const ReportRow(['BEBAN OPERASIONAL', null, null], RowStyle.section),
    for (final e in lr.bebanTunai.entries)
      ReportRow(['   ${e.key}', e.value, null], RowStyle.indent),
    ReportRow(['   Biaya Operasional Kredit (Buku Utang)', lr.bebanKredit, null], RowStyle.indent),
    ReportRow(['Total Beban Operasional', null, lr.totalBeban], RowStyle.subtotal),
    ReportRow([lr.labaBersih >= 0 ? 'LABA BERSIH' : 'RUGI BERSIH', null, lr.labaBersih],
        RowStyle.total),
  ];
  final margin = lr.totalPendapatan == 0 ? 0 : lr.labaBersih / lr.totalPendapatan * 100;
  return ReportData(
    title: JenisLaporan.labaRugi.judul,
    fileBase: _fileName(JenisLaporan.labaRugi, p),
    periode: p,
    profil: await AppDb.profil(),
    columns: const [
      ReportColumn('Uraian', flex: 6),
      ReportColumn('Rincian (Rp)', flex: 3, numeric: true),
      ReportColumn('Jumlah (Rp)', flex: 3, numeric: true),
    ],
    rows: rows,
    notes: [
      'Margin laba bersih: ${margin.toStringAsFixed(1)}% dari total pendapatan.',
      'Setoran modal, penerimaan pinjaman, pembayaran piutang, pembayaran utang dan prive tidak dihitung sebagai pendapatan/beban.',
      'Persediaan dinilai berdasarkan harga beli barang pada Buku Stok.',
    ],
  );
}

// ---------------------------------------------------------------------------
Future<ReportData> _operasional(Periode p) async {
  final masuk = await AppDb.totalPerKategori('MASUK', p.dari, p.sampai);
  final keluar = await AppDb.totalPerKategori('KELUAR', p.dari, p.sampai);
  final tMasuk = masuk.values.fold(0.0, (a, b) => a + b);
  final tKeluar = keluar.values.fold(0.0, (a, b) => a + b);
  final hariSebelum = dbDate(p.mulai.subtract(const Duration(days: 1)));
  final saldoAwal = await AppDb.saldoKas(sampai: hariSebelum);
  final saldoAkhir = await AppDb.saldoKas(sampai: p.sampai);
  final lr = await hitungLabaRugi(p);
  final trx = await AppDb.daftarTransaksi(dari: p.dari, sampai: p.sampai);
  final hari = p.selesai.difference(p.mulai).inDays + 1;
  final penjualan = (lr.pendapatanTunai[Kategori.penjualanTunai] ?? 0) + lr.penjualanKredit;
  final barang = await AppDb.daftarBarang();
  final menipis = barang.where((b) => toD(b['stok']) <= toD(b['stok_minimum'])).length;

  final rows = <ReportRow>[
    const ReportRow(['A. ARUS KAS MASUK', null, null], RowStyle.section),
    if (masuk.isEmpty) const ReportRow(['   (tidak ada pemasukan)', null, null], RowStyle.indent),
    for (final e in masuk.entries) ReportRow(['   ${e.key}', e.value, null], RowStyle.indent),
    ReportRow(['Total Kas Masuk', null, tMasuk], RowStyle.subtotal),
    const ReportRow(['B. ARUS KAS KELUAR', null, null], RowStyle.section),
    if (keluar.isEmpty) const ReportRow(['   (tidak ada pengeluaran)', null, null], RowStyle.indent),
    for (final e in keluar.entries) ReportRow(['   ${e.key}', e.value, null], RowStyle.indent),
    ReportRow(['Total Kas Keluar', null, tKeluar], RowStyle.subtotal),
    ReportRow(['C. KENAIKAN / (PENURUNAN) KAS (A - B)', null, tMasuk - tKeluar], RowStyle.total),
    ReportRow(['   Saldo Kas Awal Periode', null, saldoAwal], RowStyle.indent),
    ReportRow(['SALDO KAS AKHIR PERIODE', null, saldoAkhir], RowStyle.total),
    const ReportRow(['D. INDIKATOR OPERASIONAL', null, null], RowStyle.section),
    ReportRow(['   Jumlah transaksi kas', '${trx.length} transaksi', null], RowStyle.indent),
    ReportRow(['   Total penjualan (tunai + kredit)', null, penjualan], RowStyle.indent),
    ReportRow(['   Rata-rata penjualan per hari', null, hari == 0 ? 0 : penjualan / hari], RowStyle.indent),
    ReportRow(['   Laba / (rugi) bersih periode', null, lr.labaBersih], RowStyle.indent),
    ReportRow([
      '   Margin laba bersih',
      '${(lr.totalPendapatan == 0 ? 0 : lr.labaBersih / lr.totalPendapatan * 100).toStringAsFixed(1)} %',
      null
    ], RowStyle.indent),
    ReportRow(['   Piutang belum tertagih (akhir periode)', null,
        await AppDb.sisaUtangPiutang('piutang', sampai: p.sampai)], RowStyle.indent),
    ReportRow(['   Utang belum dibayar (akhir periode)', null,
        await AppDb.sisaUtangPiutang('utang', sampai: p.sampai)], RowStyle.indent),
    ReportRow(['   Nilai persediaan akhir', null, lr.persediaanAkhir], RowStyle.indent),
    ReportRow(['   Jenis barang stok menipis (saat ini)', '$menipis barang', null], RowStyle.indent),
  ];
  return ReportData(
    title: JenisLaporan.operasional.judul,
    fileBase: _fileName(JenisLaporan.operasional, p),
    periode: p,
    profil: await AppDb.profil(),
    columns: const [
      ReportColumn('Uraian', flex: 6),
      ReportColumn('Rincian', flex: 3, numeric: true),
      ReportColumn('Jumlah (Rp)', flex: 3, numeric: true),
    ],
    rows: rows,
    notes: ['Laporan operasional menggambarkan kegiatan kas usaha selama periode berjalan.'],
  );
}

// ---------------------------------------------------------------------------
Future<ReportData> _kasUmum(Periode p) async {
  final hariSebelum = dbDate(p.mulai.subtract(const Duration(days: 1)));
  var saldo = await AppDb.saldoKas(sampai: hariSebelum);
  final list = (await AppDb.daftarTransaksi(dari: p.dari, sampai: p.sampai)).reversed.toList();
  final rows = <ReportRow>[
    ReportRow(['', tgl(p.dari), 'Saldo awal', '', null, null, saldo], RowStyle.section),
  ];
  double tm = 0, tk = 0;
  var no = 1;
  for (final t in list) {
    final j = toD(t['jumlah']);
    final masuk = t['jenis'] == 'MASUK';
    saldo += masuk ? j : -j;
    if (masuk) {
      tm += j;
    } else {
      tk += j;
    }
    rows.add(ReportRow([
      no++,
      tgl(t['tanggal'] as String),
      _ket(t),
      t['kategori'],
      masuk ? j : null,
      masuk ? null : j,
      saldo,
    ]));
  }
  rows.add(ReportRow(['', '', 'JUMLAH', '', tm, tk, saldo], RowStyle.total));
  return ReportData(
    title: JenisLaporan.kasUmum.judul,
    fileBase: _fileName(JenisLaporan.kasUmum, p),
    periode: p,
    profil: await AppDb.profil(),
    landscape: true,
    columns: const [
      ReportColumn('No', flex: 1),
      ReportColumn('Tanggal', flex: 2),
      ReportColumn('Keterangan', flex: 5),
      ReportColumn('Kategori', flex: 3),
      ReportColumn('Debet / Masuk', flex: 3, numeric: true),
      ReportColumn('Kredit / Keluar', flex: 3, numeric: true),
      ReportColumn('Saldo', flex: 3, numeric: true),
    ],
    rows: rows,
  );
}

String _ket(Map<String, Object?> t) {
  final k = (t['keterangan'] as String?) ?? '';
  final b = t['barang_nama'] as String?;
  if (b != null && toD(t['qty']) > 0) {
    final s = '$b ${angka(toD(t['qty']))} ${t['barang_satuan'] ?? ''}'.trim();
    return k.isEmpty ? s : '$k ($s)';
  }
  return k.isEmpty ? '-' : k;
}

// ---------------------------------------------------------------------------
Future<ReportData> _bukuKas(Periode p, String jenis) async {
  final list = (await AppDb.daftarTransaksi(jenis: jenis, dari: p.dari, sampai: p.sampai))
      .reversed
      .toList();
  double total = 0;
  var no = 1;
  final rows = <ReportRow>[];
  for (final t in list) {
    total += toD(t['jumlah']);
    rows.add(ReportRow([no++, tgl(t['tanggal'] as String), t['kategori'], _ket(t), toD(t['jumlah'])]));
  }
  if (rows.isEmpty) rows.add(const ReportRow(['', '', '(tidak ada data)', '', null]));
  rows.add(ReportRow(['', '', 'TOTAL', '', total], RowStyle.total));
  final per = await AppDb.totalPerKategori(jenis, p.dari, p.sampai);
  final j = jenis == 'MASUK' ? JenisLaporan.kasMasuk : JenisLaporan.kasKeluar;
  return ReportData(
    title: j.judul,
    fileBase: _fileName(j, p),
    periode: p,
    profil: await AppDb.profil(),
    columns: const [
      ReportColumn('No', flex: 1),
      ReportColumn('Tanggal', flex: 2),
      ReportColumn('Kategori', flex: 3),
      ReportColumn('Keterangan', flex: 5),
      ReportColumn('Jumlah (Rp)', flex: 3, numeric: true),
    ],
    rows: rows,
    notes: [for (final e in per.entries) 'Subtotal ${e.key}: ${rupiah(e.value)}'],
  );
}

// ---------------------------------------------------------------------------
Future<ReportData> _utangPiutang(Periode p, String tabel) async {
  final isP = tabel == 'piutang';
  final d = await AppDb.db;
  final ref = isP ? 'PIUTANG' : 'UTANG';
  final items = await d.rawQuery(
      'SELECT * FROM $tabel WHERE tanggal <= ? ORDER BY tanggal, id', [p.sampai]);
  final rows = <ReportRow>[];
  double tJumlah = 0, tBayar = 0, tSisa = 0;
  var no = 1;
  final today = dbDate(DateTime.now());
  for (final it in items) {
    final id = it['id'] as int;
    final before = await d.rawQuery(
        'SELECT COALESCE(SUM(jumlah),0) s FROM transaksi WHERE ref_tipe=? AND ref_id=? AND tanggal < ?',
        [ref, id, p.dari]);
    final upto = await d.rawQuery(
        'SELECT COALESCE(SUM(jumlah),0) s FROM transaksi WHERE ref_tipe=? AND ref_id=? AND tanggal <= ?',
        [ref, id, p.sampai]);
    final jumlah = toD(it['jumlah']);
    final paidBefore = toD(before.first['s']);
    // Lewati yang sudah lunas sebelum periode dimulai
    if ((it['tanggal'] as String).compareTo(p.dari) < 0 && paidBefore >= jumlah - 0.5) continue;
    final dibayar = toD(upto.first['s']);
    final sisa = (jumlah - dibayar) < 0.5 ? 0.0 : jumlah - dibayar;
    final jt = it['jatuh_tempo'] as String?;
    String status;
    if (sisa == 0) {
      status = 'Lunas';
    } else if (jt != null && jt.isNotEmpty && jt.compareTo(today) < 0) {
      status = 'Jatuh tempo';
    } else {
      status = dibayar > 0 ? 'Dicicil' : 'Belum bayar';
    }
    tJumlah += jumlah;
    tBayar += dibayar;
    tSisa += sisa;
    rows.add(ReportRow([
      no++,
      tgl(it['tanggal'] as String),
      it['nama'],
      [it['jenis'], it['keterangan']]
          .whereType<String>()
          .where((e) => e.isNotEmpty)
          .join(' - '),
      jt == null || jt.isEmpty ? '-' : tgl(jt),
      jumlah,
      dibayar,
      sisa,
      status,
    ]));
  }
  if (rows.isEmpty) {
    rows.add(const ReportRow(['', '', '(tidak ada data)', '', '', null, null, null, '']));
  }
  rows.add(ReportRow(['', '', 'TOTAL', '', '', tJumlah, tBayar, tSisa, ''], RowStyle.total));
  final j = isP ? JenisLaporan.piutang : JenisLaporan.utang;
  return ReportData(
    title: j.judul,
    fileBase: _fileName(j, p),
    periode: p,
    profil: await AppDb.profil(),
    landscape: true,
    columns: [
      const ReportColumn('No', flex: 1),
      const ReportColumn('Tanggal', flex: 2),
      ReportColumn(isP ? 'Pelanggan' : 'Supplier / Pemberi Pinjaman', flex: 3),
      const ReportColumn('Keterangan', flex: 4),
      const ReportColumn('Jatuh Tempo', flex: 2),
      const ReportColumn('Jumlah', flex: 2, numeric: true),
      const ReportColumn('Dibayar', flex: 2, numeric: true),
      const ReportColumn('Sisa', flex: 2, numeric: true),
      const ReportColumn('Status', flex: 2),
    ],
    rows: rows,
    notes: [
      isP
          ? 'Piutang bertambah dari penjualan kredit dan berkurang dari transaksi "Pembayaran Piutang".'
          : 'Utang bertambah dari pembelian/biaya kredit atau pinjaman, dan berkurang dari transaksi "Pembayaran Utang".',
    ],
  );
}

// ---------------------------------------------------------------------------
Future<ReportData> _stok(Periode p) async {
  final d = await AppDb.db;
  final list = await d.query('barang', orderBy: 'nama COLLATE NOCASE');
  final rows = <ReportRow>[];
  double tNilai = 0;
  var no = 1;
  for (final b in list) {
    final id = b['id'] as int;
    final awal = await AppDb.stokBarang(id, sebelum: p.dari);
    final r = await d.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN jenis='MASUK' THEN qty END),0) m,
        COALESCE(SUM(CASE WHEN jenis='KELUAR' THEN qty END),0) k
      FROM mutasi_stok WHERE barang_id=? AND tanggal BETWEEN ? AND ?''', [id, p.dari, p.sampai]);
    final masuk = toD(r.first['m']);
    final keluar = toD(r.first['k']);
    final akhir = awal + masuk - keluar;
    final nilai = akhir * toD(b['harga_beli']);
    tNilai += nilai;
    rows.add(ReportRow([
      no++,
      b['kode'] ?? '',
      b['nama'],
      b['satuan'] ?? '',
      awal,
      masuk,
      keluar,
      akhir,
      toD(b['harga_beli']),
      nilai,
      akhir <= toD(b['stok_minimum']) ? 'Menipis' : 'Aman',
    ]));
  }
  if (rows.isEmpty) {
    rows.add(const ReportRow(['', '', '(belum ada barang)', '', null, null, null, null, null, null, '']));
  }
  rows.add(ReportRow(['', '', 'TOTAL NILAI PERSEDIAAN', '', null, null, null, null, null, tNilai, ''],
      RowStyle.total));
  return ReportData(
    title: JenisLaporan.stok.judul,
    fileBase: _fileName(JenisLaporan.stok, p),
    periode: p,
    profil: await AppDb.profil(),
    landscape: true,
    columns: const [
      ReportColumn('No', flex: 1),
      ReportColumn('Kode', flex: 2),
      ReportColumn('Nama Barang', flex: 4),
      ReportColumn('Satuan', flex: 2),
      ReportColumn('Stok Awal', flex: 2, numeric: true),
      ReportColumn('Masuk', flex: 2, numeric: true),
      ReportColumn('Keluar', flex: 2, numeric: true),
      ReportColumn('Stok Akhir', flex: 2, numeric: true),
      ReportColumn('Harga Beli', flex: 2, numeric: true),
      ReportColumn('Nilai Persediaan', flex: 3, numeric: true),
      ReportColumn('Status', flex: 2),
    ],
    rows: rows,
    notes: ['Nilai persediaan = stok akhir x harga beli.'],
  );
}
