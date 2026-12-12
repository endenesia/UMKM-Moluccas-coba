import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../utils/format.dart';

/// ============================================================
///  DATABASE LOKAL UMKM MOLUCCAS
///  Seluruh data disimpan di file SQLite "umkm_moluccas.db" pada
///  memori internal HP masing-masing. Tidak ada server / database
///  eksternal. File ini ikut terhapus bila aplikasi di-uninstall,
///  jadi gunakan menu Pengaturan > Cadangkan Data secara berkala.
/// ============================================================

class Kategori {
  // --- Pemasukan ---
  static const penjualanTunai = 'Penjualan Tunai';
  static const pembayaranPiutang = 'Pembayaran Piutang';
  static const pemasukanLain = 'Pemasukan Lain-lain';
  static const modalPemilik = 'Setoran Modal Pemilik';
  static const penerimaanPinjaman = 'Penerimaan Pinjaman';

  // --- Pengeluaran ---
  static const bahanBaku = 'Bahan Baku/Stok';
  static const upahGaji = 'Upah/Gaji';
  static const biayaOperasional = 'Biaya Operasional';
  static const pembayaranUtang = 'Pembayaran Utang';
  static const pengeluaranLain = 'Pengeluaran Lain-lain';
  static const prive = 'Pengambilan Pribadi (Prive)';

  /// Kategori yang bisa dipilih manual pada form
  static const pemasukan = [
    penjualanTunai,
    pembayaranPiutang,
    pemasukanLain,
    modalPemilik,
  ];
  static const pengeluaran = [
    bahanBaku,
    upahGaji,
    biayaOperasional,
    pembayaranUtang,
    pengeluaranLain,
    prive,
  ];

  /// Masuk ke "Pendapatan" pada Laba Rugi
  static const pendapatan = [penjualanTunai, pemasukanLain];

  /// Masuk ke "Beban Operasional" pada Laba Rugi
  static const beban = [upahGaji, biayaOperasional, pengeluaranLain];

  static String keterangan(String k) {
    switch (k) {
      case penjualanTunai:
        return 'Uang dari penjualan yang dibayar langsung. Bisa dihubungkan ke barang agar stok otomatis berkurang.';
      case pembayaranPiutang:
        return 'Pelanggan melunasi / mencicil tagihan. Pilih piutangnya agar sisa tagihan otomatis berkurang.';
      case pemasukanLain:
        return 'Pendapatan di luar penjualan utama (mis. jasa sampingan, bonus).';
      case modalPemilik:
        return 'Uang pribadi pemilik yang dimasukkan ke usaha. Bukan pendapatan.';
      case bahanBaku:
        return 'Belanja bahan baku / barang dagangan secara tunai. Bisa dihubungkan ke barang agar stok bertambah.';
      case upahGaji:
        return 'Upah harian, gaji karyawan, honor.';
      case biayaOperasional:
        return 'Listrik, air, sewa, transport, BBM, pulsa, kemasan, dll.';
      case pembayaranUtang:
        return 'Membayar / mencicil utang ke supplier atau pinjaman. Pilih utangnya agar sisa utang berkurang.';
      case pengeluaranLain:
        return 'Biaya usaha lain yang tidak masuk kategori di atas.';
      case prive:
        return 'Uang usaha yang dipakai untuk keperluan pribadi. Bukan biaya usaha.';
      default:
        return '';
    }
  }
}

class JenisUtang {
  static const pembelian = 'Pembelian Bahan Baku/Stok';
  static const biaya = 'Biaya Operasional';
  static const pinjaman = 'Pinjaman Modal';
  static const semua = [pembelian, biaya, pinjaman];
}

class AppDb {
  AppDb._();
  static Database? _db;
  static const fileName = 'umkm_moluccas.db';

  static Future<String> path() async =>
      p.join(await getDatabasesPath(), fileName);

  static Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  static Future<Database> _open() async {
    return openDatabase(
      await path(),
      version: 1,
      onConfigure: (d) async => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE profil(
            id INTEGER PRIMARY KEY,
            nama_usaha TEXT, pemilik TEXT, jenis_usaha TEXT,
            alamat TEXT, kabupaten TEXT, telepon TEXT,
            nib TEXT, npwp TEXT,
            saldo_awal_kas REAL DEFAULT 0
          )''');
        await d.insert('profil', {
          'id': 1,
          'nama_usaha': 'Usaha Saya',
          'pemilik': '',
          'jenis_usaha': '',
          'alamat': '',
          'kabupaten': 'Kota Ambon',
          'telepon': '',
          'nib': '',
          'npwp': '',
          'saldo_awal_kas': 0,
        });
        await d.execute('''
          CREATE TABLE barang(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kode TEXT, nama TEXT NOT NULL, satuan TEXT,
            harga_beli REAL DEFAULT 0, harga_jual REAL DEFAULT 0,
            stok_awal REAL DEFAULT 0, stok_minimum REAL DEFAULT 0
          )''');
        await d.execute('''
          CREATE TABLE transaksi(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tanggal TEXT NOT NULL,
            jenis TEXT NOT NULL,          -- MASUK / KELUAR
            kategori TEXT NOT NULL,
            keterangan TEXT,
            jumlah REAL NOT NULL,
            barang_id INTEGER, qty REAL,
            ref_tipe TEXT, ref_id INTEGER, -- PIUTANG / UTANG / PINJAMAN
            created_at TEXT
          )''');
        await d.execute('''
          CREATE TABLE mutasi_stok(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            barang_id INTEGER NOT NULL REFERENCES barang(id) ON DELETE CASCADE,
            tanggal TEXT NOT NULL,
            jenis TEXT NOT NULL,          -- MASUK / KELUAR
            qty REAL NOT NULL,
            harga REAL DEFAULT 0,
            keterangan TEXT,
            sumber TEXT,                  -- TRANSAKSI / PIUTANG / UTANG / MANUAL
            sumber_id INTEGER
          )''');
        for (final t in ['piutang', 'utang']) {
          await d.execute('''
            CREATE TABLE $t(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nama TEXT NOT NULL,          -- pelanggan / supplier
              telepon TEXT,
              tanggal TEXT NOT NULL,
              jatuh_tempo TEXT,
              jenis TEXT,
              keterangan TEXT,
              jumlah REAL NOT NULL,
              barang_id INTEGER, qty REAL
            )''');
        }
        await d.execute('CREATE INDEX ix_trx_tgl ON transaksi(tanggal)');
        await d.execute('CREATE INDEX ix_mut_brg ON mutasi_stok(barang_id, tanggal)');
      },
    );
  }

  static Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  // ------------------------------------------------------------------
  // PROFIL
  // ------------------------------------------------------------------
  static Future<Map<String, Object?>> profil() async {
    final r = await (await db).query('profil', where: 'id = 1');
    return r.first;
  }

  static Future<void> simpanProfil(Map<String, Object?> data) async {
    await (await db).update('profil', data, where: 'id = 1');
  }

  // ------------------------------------------------------------------
  // TRANSAKSI KAS (Pemasukan & Pengeluaran)
  // ------------------------------------------------------------------
  static Future<int> tambahTransaksi({
    required String tanggal,
    required String jenis,
    required String kategori,
    required double jumlah,
    String? keterangan,
    int? barangId,
    double? qty,
    String? refTipe,
    int? refId,
  }) async {
    final d = await db;
    return d.transaction((txn) async {
      final id = await txn.insert('transaksi', {
        'tanggal': tanggal,
        'jenis': jenis,
        'kategori': kategori,
        'keterangan': keterangan,
        'jumlah': jumlah,
        'barang_id': barangId,
        'qty': qty,
        'ref_tipe': refTipe,
        'ref_id': refId,
        'created_at': DateTime.now().toIso8601String(),
      });
      // Hubungkan ke Buku Stok
      if (barangId != null && (qty ?? 0) > 0) {
        String? arah;
        if (kategori == Kategori.penjualanTunai) arah = 'KELUAR';
        if (kategori == Kategori.bahanBaku) arah = 'MASUK';
        if (arah != null) {
          await txn.insert('mutasi_stok', {
            'barang_id': barangId,
            'tanggal': tanggal,
            'jenis': arah,
            'qty': qty,
            'harga': jumlah / qty!,
            'keterangan': '$kategori${keterangan != null && keterangan.isNotEmpty ? ' - $keterangan' : ''}',
            'sumber': 'TRANSAKSI',
            'sumber_id': id,
          });
        }
      }
      return id;
    });
  }

  static Future<void> hapusTransaksi(int id) async {
    final d = await db;
    await d.transaction((txn) async {
      await txn.delete('mutasi_stok',
          where: "sumber = 'TRANSAKSI' AND sumber_id = ?", whereArgs: [id]);
      await txn.delete('transaksi', where: 'id = ?', whereArgs: [id]);
    });
  }

  static Future<List<Map<String, Object?>>> daftarTransaksi({
    String? jenis,
    String? dari,
    String? sampai,
    String? cari,
    String? kategori,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (jenis != null) {
      where.add('t.jenis = ?');
      args.add(jenis);
    }
    if (kategori != null) {
      where.add('t.kategori = ?');
      args.add(kategori);
    }
    if (dari != null) {
      where.add('t.tanggal >= ?');
      args.add(dari);
    }
    if (sampai != null) {
      where.add('t.tanggal <= ?');
      args.add(sampai);
    }
    if (cari != null && cari.trim().isNotEmpty) {
      where.add('(t.keterangan LIKE ? OR t.kategori LIKE ? OR b.nama LIKE ?)');
      final q = '%${cari.trim()}%';
      args.addAll([q, q, q]);
    }
    return (await db).rawQuery('''
      SELECT t.*, b.nama AS barang_nama, b.satuan AS barang_satuan
      FROM transaksi t LEFT JOIN barang b ON b.id = t.barang_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY t.tanggal DESC, t.id DESC
    ''', args);
  }

  static Future<double> totalKas({
    required String jenis,
    String? dari,
    String? sampai,
    List<String>? kategori,
  }) async {
    final where = <String>['jenis = ?'];
    final args = <Object?>[jenis];
    if (dari != null) {
      where.add('tanggal >= ?');
      args.add(dari);
    }
    if (sampai != null) {
      where.add('tanggal <= ?');
      args.add(sampai);
    }
    if (kategori != null) {
      where.add('kategori IN (${List.filled(kategori.length, '?').join(',')})');
      args.addAll(kategori);
    }
    final r = await (await db).rawQuery(
        'SELECT COALESCE(SUM(jumlah),0) AS s FROM transaksi WHERE ${where.join(' AND ')}',
        args);
    return _d(r.first['s']);
  }

  /// Total per kategori dalam periode
  static Future<Map<String, double>> totalPerKategori(
      String jenis, String dari, String sampai) async {
    final r = await (await db).rawQuery('''
      SELECT kategori, SUM(jumlah) AS s FROM transaksi
      WHERE jenis = ? AND tanggal BETWEEN ? AND ?
      GROUP BY kategori ORDER BY s DESC
    ''', [jenis, dari, sampai]);
    return {for (final e in r) e['kategori'] as String: _d(e['s'])};
  }

  /// Saldo kas pada akhir tanggal [sampai] (inklusif). Jika null = saldo saat ini.
  static Future<double> saldoKas({String? sampai}) async {
    final pr = await profil();
    final masuk = await totalKas(jenis: 'MASUK', sampai: sampai);
    final keluar = await totalKas(jenis: 'KELUAR', sampai: sampai);
    return _d(pr['saldo_awal_kas']) + masuk - keluar;
  }

  // ------------------------------------------------------------------
  // BARANG & STOK
  // ------------------------------------------------------------------
  static Future<int> simpanBarang(Map<String, Object?> data, {int? id}) async {
    final d = await db;
    if (id == null) return d.insert('barang', data);
    await d.update('barang', data, where: 'id = ?', whereArgs: [id]);
    return id;
  }

  static Future<void> hapusBarang(int id) async {
    await (await db).delete('barang', where: 'id = ?', whereArgs: [id]);
  }

  /// Daftar barang beserta stok terkini
  static Future<List<Map<String, Object?>>> daftarBarang({String? cari}) async {
    final args = <Object?>[];
    var w = '';
    if (cari != null && cari.trim().isNotEmpty) {
      w = 'WHERE b.nama LIKE ? OR b.kode LIKE ?';
      args.addAll(['%${cari.trim()}%', '%${cari.trim()}%']);
    }
    return (await db).rawQuery('''
      SELECT b.*,
        b.stok_awal
        + COALESCE((SELECT SUM(qty) FROM mutasi_stok m WHERE m.barang_id=b.id AND m.jenis='MASUK'),0)
        - COALESCE((SELECT SUM(qty) FROM mutasi_stok m WHERE m.barang_id=b.id AND m.jenis='KELUAR'),0)
        AS stok
      FROM barang b $w ORDER BY b.nama COLLATE NOCASE
    ''', args);
  }

  static Future<Map<String, Object?>?> barang(int id) async {
    final r = await (await db).query('barang', where: 'id = ?', whereArgs: [id]);
    return r.isEmpty ? null : r.first;
  }

  /// Stok satu barang per akhir tanggal [sampai] (null = semua), atau sebelum [sebelum]
  static Future<double> stokBarang(int id, {String? sampai, String? sebelum}) async {
    final d = await db;
    final b = await barang(id);
    if (b == null) return 0;
    var w = 'barang_id = ?';
    final args = <Object?>[id];
    if (sampai != null) {
      w += ' AND tanggal <= ?';
      args.add(sampai);
    }
    if (sebelum != null) {
      w += ' AND tanggal < ?';
      args.add(sebelum);
    }
    final r = await d.rawQuery('''
      SELECT
        COALESCE(SUM(CASE WHEN jenis='MASUK' THEN qty END),0) AS masuk,
        COALESCE(SUM(CASE WHEN jenis='KELUAR' THEN qty END),0) AS keluar
      FROM mutasi_stok WHERE $w''', args);
    return _d(b['stok_awal']) + _d(r.first['masuk']) - _d(r.first['keluar']);
  }

  static Future<List<Map<String, Object?>>> mutasiBarang(int barangId) async {
    return (await db).query('mutasi_stok',
        where: 'barang_id = ?',
        whereArgs: [barangId],
        orderBy: 'tanggal DESC, id DESC');
  }

  static Future<void> tambahMutasiManual({
    required int barangId,
    required String tanggal,
    required String jenis,
    required double qty,
    double harga = 0,
    String? keterangan,
  }) async {
    await (await db).insert('mutasi_stok', {
      'barang_id': barangId,
      'tanggal': tanggal,
      'jenis': jenis,
      'qty': qty,
      'harga': harga,
      'keterangan': keterangan,
      'sumber': 'MANUAL',
    });
  }

  static Future<void> hapusMutasi(int id) async {
    await (await db).delete('mutasi_stok', where: 'id = ?', whereArgs: [id]);
  }

  /// Nilai persediaan (qty x harga beli) per akhir tanggal; sebelum = posisi awal periode
  static Future<double> nilaiPersediaan({String? sampai, String? sebelum}) async {
    final d = await db;
    final list = await d.query('barang');
    double total = 0;
    for (final b in list) {
      final s = await stokBarang(b['id'] as int, sampai: sampai, sebelum: sebelum);
      total += s * _d(b['harga_beli']);
    }
    return total;
  }

  // ------------------------------------------------------------------
  // PIUTANG & UTANG  (tabel = 'piutang' atau 'utang')
  // ------------------------------------------------------------------
  static String _refTipe(String tabel) => tabel == 'piutang' ? 'PIUTANG' : 'UTANG';

  static Future<int> tambahUtangPiutang(
    String tabel, {
    required String nama,
    String? telepon,
    required String tanggal,
    String? jatuhTempo,
    required String jenis,
    String? keterangan,
    required double jumlah,
    int? barangId,
    double? qty,
  }) async {
    final d = await db;
    return d.transaction((txn) async {
      final id = await txn.insert(tabel, {
        'nama': nama,
        'telepon': telepon,
        'tanggal': tanggal,
        'jatuh_tempo': jatuhTempo,
        'jenis': jenis,
        'keterangan': keterangan,
        'jumlah': jumlah,
        'barang_id': barangId,
        'qty': qty,
      });
      // Penjualan kredit -> stok keluar ; Pembelian kredit -> stok masuk
      if (barangId != null && (qty ?? 0) > 0) {
        final arah = tabel == 'piutang' ? 'KELUAR' : 'MASUK';
        if (tabel == 'piutang' || jenis == JenisUtang.pembelian) {
          await txn.insert('mutasi_stok', {
            'barang_id': barangId,
            'tanggal': tanggal,
            'jenis': arah,
            'qty': qty,
            'harga': jumlah / qty!,
            'keterangan': tabel == 'piutang'
                ? 'Penjualan kredit - $nama'
                : 'Pembelian kredit - $nama',
            'sumber': _refTipe(tabel),
            'sumber_id': id,
          });
        }
      }
      // Pinjaman modal -> uang kas masuk
      if (tabel == 'utang' && jenis == JenisUtang.pinjaman) {
        await txn.insert('transaksi', {
          'tanggal': tanggal,
          'jenis': 'MASUK',
          'kategori': Kategori.penerimaanPinjaman,
          'keterangan': 'Pinjaman dari $nama',
          'jumlah': jumlah,
          'ref_tipe': 'PINJAMAN',
          'ref_id': id,
          'created_at': DateTime.now().toIso8601String(),
        });
      }
      return id;
    });
  }

  static Future<void> hapusUtangPiutang(String tabel, int id) async {
    final d = await db;
    final ref = _refTipe(tabel);
    await d.transaction((txn) async {
      await txn.delete('transaksi',
          where: 'ref_tipe = ? AND ref_id = ?', whereArgs: [ref, id]);
      if (tabel == 'utang') {
        await txn.delete('transaksi',
            where: "ref_tipe = 'PINJAMAN' AND ref_id = ?", whereArgs: [id]);
      }
      await txn.delete('mutasi_stok',
          where: 'sumber = ? AND sumber_id = ?', whereArgs: [ref, id]);
      await txn.delete(tabel, where: 'id = ?', whereArgs: [id]);
    });
  }

  /// status: 'belum' | 'lunas' | null(semua)
  static Future<List<Map<String, Object?>>> daftarUtangPiutang(String tabel,
      {String? status, String? cari}) async {
    final ref = _refTipe(tabel);
    final rows = await (await db).rawQuery('''
      SELECT x.*, b.nama AS barang_nama, b.satuan AS barang_satuan,
        COALESCE((SELECT SUM(jumlah) FROM transaksi t WHERE t.ref_tipe = ? AND t.ref_id = x.id),0) AS dibayar
      FROM $tabel x LEFT JOIN barang b ON b.id = x.barang_id
      ${cari != null && cari.trim().isNotEmpty ? "WHERE x.nama LIKE '%' || ? || '%' OR x.keterangan LIKE '%' || ? || '%'" : ''}
      ORDER BY x.tanggal DESC, x.id DESC
    ''', [ref, if (cari != null && cari.trim().isNotEmpty) ...[cari.trim(), cari.trim()]]);
    final out = <Map<String, Object?>>[];
    for (final r in rows) {
      final m = Map<String, Object?>.from(r);
      final sisa = _d(m['jumlah']) - _d(m['dibayar']);
      m['sisa'] = sisa < 0.5 ? 0.0 : sisa;
      final lunas = sisa < 0.5;
      if (status == 'belum' && lunas) continue;
      if (status == 'lunas' && !lunas) continue;
      out.add(m);
    }
    return out;
  }

  static Future<List<Map<String, Object?>>> pembayaran(String tabel, int id) async {
    return (await db).query('transaksi',
        where: 'ref_tipe = ? AND ref_id = ?',
        whereArgs: [_refTipe(tabel), id],
        orderBy: 'tanggal DESC');
  }

  static Future<void> bayar(String tabel, Map<String, Object?> item,
      {required String tanggal, required double jumlah, String? keterangan}) async {
    final isPiutang = tabel == 'piutang';
    await tambahTransaksi(
      tanggal: tanggal,
      jenis: isPiutang ? 'MASUK' : 'KELUAR',
      kategori: isPiutang ? Kategori.pembayaranPiutang : Kategori.pembayaranUtang,
      jumlah: jumlah,
      keterangan: keterangan?.isNotEmpty == true
          ? keterangan
          : '${isPiutang ? 'Pelunasan dari' : 'Bayar ke'} ${item['nama']}',
      refTipe: _refTipe(tabel),
      refId: item['id'] as int,
    );
  }

  /// Total (jumlah) utang/piutang yang terjadi dalam periode, opsional per jenis
  static Future<double> totalUtangPiutangBaru(String tabel, String dari, String sampai,
      {String? jenis}) async {
    final r = await (await db).rawQuery(
        'SELECT COALESCE(SUM(jumlah),0) s FROM $tabel WHERE tanggal BETWEEN ? AND ?'
        '${jenis != null ? ' AND jenis = ?' : ''}',
        [dari, sampai, if (jenis != null) jenis]);
    return _d(r.first['s']);
  }

  /// Sisa utang/piutang pada akhir tanggal [sampai]
  static Future<double> sisaUtangPiutang(String tabel, {String? sampai}) async {
    final ref = _refTipe(tabel);
    final s = sampai ?? '9999-12-31';
    final r = await (await db).rawQuery('''
      SELECT
       COALESCE((SELECT SUM(jumlah) FROM $tabel WHERE tanggal <= ?),0) -
       COALESCE((SELECT SUM(jumlah) FROM transaksi WHERE ref_tipe = ? AND tanggal <= ?),0) AS s
    ''', [s, ref, s]);
    final v = _d(r.first['s']);
    return v < 0 ? 0 : v;
  }

  static Future<int> jumlahJatuhTempo(String tabel) async {
    final today = dbDate(DateTime.now());
    final list = await daftarUtangPiutang(tabel, status: 'belum');
    return list
        .where((e) =>
            (e['jatuh_tempo'] as String?) != null &&
            (e['jatuh_tempo'] as String).isNotEmpty &&
            (e['jatuh_tempo'] as String).compareTo(today) <= 0)
        .length;
  }

  // ------------------------------------------------------------------
  // CADANGAN, PULIHKAN, RESET, DATA CONTOH
  // ------------------------------------------------------------------
  static Future<File> salinDatabaseKe(String tujuan) async {
    await close();
    final f = await File(await path()).copy(tujuan);
    await db;
    return f;
  }

  /// Memulihkan dari file .db hasil cadangan. Mengembalikan pesan error bila gagal.
  static Future<String?> pulihkanDari(String sumber) async {
    try {
      final test = await openDatabase(sumber, readOnly: true, singleInstance: false);
      final t = await test.rawQuery(
          "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('transaksi','barang','profil')");
      await test.close();
      if (t.length < 3) return 'File bukan cadangan UMKM Moluccas yang valid.';
      await close();
      final tujuan = await path();
      for (final ext in ['-wal', '-shm', '-journal']) {
        final f = File('$tujuan$ext');
        if (await f.exists()) await f.delete();
      }
      await File(sumber).copy(tujuan);
      await db;
      return null;
    } catch (e) {
      await db;
      return 'Gagal memulihkan: $e';
    }
  }

  static Future<void> hapusSemuaData() async {
    final d = await db;
    await d.transaction((txn) async {
      for (final t in ['transaksi', 'mutasi_stok', 'piutang', 'utang', 'barang']) {
        await txn.delete(t);
      }
      await txn.update('profil', {'saldo_awal_kas': 0});
    });
  }

  /// Mengisi data contoh agar pengguna bisa mencoba semua fitur
  static Future<void> isiDataContoh() async {
    final now = DateTime.now();
    String t(int day) => dbDate(DateTime(now.year, now.month, day > now.day ? now.day : day));
    await simpanProfil({
      'nama_usaha': 'Toko Pala & Cengkeh Banda',
      'pemilik': 'Ibu Maria Latuconsina',
      'jenis_usaha': 'Perdagangan rempah & olahan',
      'alamat': 'Jl. Pattimura No. 12',
      'kabupaten': 'Kota Ambon',
      'telepon': '0812-0000-0000',
      'saldo_awal_kas': 5000000,
    });
    final pala = await simpanBarang({
      'kode': 'BRG-001', 'nama': 'Biji Pala Kering', 'satuan': 'kg',
      'harga_beli': 85000, 'harga_jual': 120000, 'stok_awal': 20, 'stok_minimum': 5,
    });
    final cengkeh = await simpanBarang({
      'kode': 'BRG-002', 'nama': 'Cengkeh Kering', 'satuan': 'kg',
      'harga_beli': 95000, 'harga_jual': 130000, 'stok_awal': 15, 'stok_minimum': 5,
    });
    final sirup = await simpanBarang({
      'kode': 'BRG-003', 'nama': 'Sirup Pala 500 ml', 'satuan': 'botol',
      'harga_beli': 18000, 'harga_jual': 30000, 'stok_awal': 40, 'stok_minimum': 10,
    });
    await tambahTransaksi(tanggal: t(1), jenis: 'MASUK', kategori: Kategori.penjualanTunai,
        jumlah: 600000, keterangan: 'Penjualan pasar Mardika', barangId: pala, qty: 5);
    await tambahTransaksi(tanggal: t(2), jenis: 'KELUAR', kategori: Kategori.bahanBaku,
        jumlah: 950000, keterangan: 'Beli cengkeh dari petani Saparua', barangId: cengkeh, qty: 10);
    await tambahTransaksi(tanggal: t(3), jenis: 'MASUK', kategori: Kategori.penjualanTunai,
        jumlah: 450000, keterangan: 'Penjualan sirup', barangId: sirup, qty: 15);
    await tambahTransaksi(tanggal: t(5), jenis: 'KELUAR', kategori: Kategori.upahGaji,
        jumlah: 400000, keterangan: 'Upah 2 karyawan (mingguan)');
    await tambahTransaksi(tanggal: t(6), jenis: 'KELUAR', kategori: Kategori.biayaOperasional,
        jumlah: 250000, keterangan: 'Listrik & air');
    await tambahTransaksi(tanggal: t(8), jenis: 'MASUK', kategori: Kategori.penjualanTunai,
        jumlah: 1500000, keterangan: 'Pesanan hotel', barangId: cengkeh, qty: 10);
    await tambahTransaksi(tanggal: t(9), jenis: 'KELUAR', kategori: Kategori.biayaOperasional,
        jumlah: 150000, keterangan: 'Ongkos kapal & transport');
    final p1 = await tambahUtangPiutang('piutang',
        nama: 'Rumah Makan Sagu', telepon: '0813-1111-2222', tanggal: t(4),
        jatuhTempo: t(10), jenis: 'Penjualan Kredit', keterangan: 'Sirup pala 10 botol',
        jumlah: 300000, barangId: sirup, qty: 10);
    await tambahUtangPiutang('piutang',
        nama: 'Toko Oleh-oleh Amboina', tanggal: t(7),
        jatuhTempo: dbDate(now.add(const Duration(days: 14))), jenis: 'Penjualan Kredit',
        keterangan: 'Biji pala 4 kg', jumlah: 480000, barangId: pala, qty: 4);
    await tambahUtangPiutang('utang',
        nama: 'UD Rempah Seram', telepon: '0812-3333-4444', tanggal: t(3),
        jatuhTempo: dbDate(now.add(const Duration(days: 20))), jenis: JenisUtang.pembelian,
        keterangan: 'Biji pala 10 kg', jumlah: 850000, barangId: pala, qty: 10);
    await bayar('piutang', {'id': p1, 'nama': 'Rumah Makan Sagu'},
        tanggal: t(9), jumlah: 150000);
  }

  static double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
}

double toD(Object? v) => (v as num?)?.toDouble() ?? 0;
