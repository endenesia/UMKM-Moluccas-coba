import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'laporan_screen.dart';
import 'legalitas_screen.dart' show bukaSitus;

class Penyalur {
  final String nama;
  final String ket;
  final String url;
  final Color warna;
  const Penyalur(this.nama, this.ket, this.url, this.warna);
}

const penyalurKur = <Penyalur>[
  Penyalur('Bank BRI', 'Penyalur KUR terbesar, cabang & unit hingga kecamatan. Bisa ajukan online.', 'https://kur.bri.co.id',
      Color(0xFF00529C)),
  Penyalur('Bank Mandiri', 'KUR Super Mikro, Mikro, Kecil, KUR PMI & KUR Khusus.', 'https://www.bankmandiri.co.id',
      Color(0xFF003D79)),
  Penyalur('Bank BNI', 'KUR Super Mikro, Mikro, Kecil & KUR Penempatan PMI.', 'https://www.bni.co.id', Color(0xFFF15A23)),
  Penyalur('Bank BTN', 'Penyalur KUR untuk usaha produktif, termasuk sektor perumahan.', 'https://www.btn.co.id',
      Color(0xFF1B3F8B)),
  Penyalur('Bank Maluku-Malut', 'Bank Pembangunan Daerah Maluku & Maluku Utara, cabang di kabupaten/kota.',
      'https://www.bankmalukumalut.co.id', Color(0xFF0E7C3A)),
  Penyalur('PT. Pegadaian', 'Lembaga keuangan bukan bank penyalur KUR (skema gadai/fidusia).', 'https://www.pegadaian.co.id',
      Color(0xFF00A651)),
];

const penyalurUmi = <Penyalur>[
  Penyalur('PT. Pegadaian', 'Pembiayaan UMi individu (produk Kreasi UMi), jaminan BPKB/emas sesuai ketentuan.',
      'https://www.pegadaian.co.id', Color(0xFF00A651)),
  Penyalur('PT. PNM (Permodalan Nasional Madani)',
      'UMi berkelompok untuk perempuan prasejahtera (PNM Mekaar) & pendampingan usaha.', 'https://www.pnm.co.id',
      Color(0xFF0072BC)),
];

class PembiayaanScreen extends StatelessWidget {
  const PembiayaanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pembiayaan UMKM'),
          bottom: const TabBar(tabs: [
            Tab(text: 'KUR'),
            Tab(text: 'UMi'),
          ]),
        ),
        body: const TabBarView(children: [_KurTab(), _UmiTab()]),
      ),
    );
  }
}

class _KurTab extends StatelessWidget {
  const _KurTab();
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const _Hero(
        judul: 'Kredit Usaha Rakyat (KUR)',
        isi: 'Kredit/pembiayaan modal kerja & investasi dari pemerintah melalui bank/lembaga penyalur '
            'dengan bunga rendah yang disubsidi. Untuk usaha mikro, kecil dan menengah yang produktif & layak.',
        warna: AppColors.blue,
        icon: Icons.account_balance_rounded,
      ),
      const SectionTitle('Jenis KUR, Plafon & Bunga'),
      const _JenisTable(),
      const Padding(
        padding: EdgeInsets.only(top: 6),
        child: Text(
          'Bunga efektif per tahun. Untuk KUR Mikro/Kecil, bunga dapat naik bertahap bagi debitur yang '
          'mengakses KUR berulang. Selalu konfirmasi ke bank penyalur karena ketentuan dapat berubah.',
          style: TextStyle(fontSize: 11.5, color: Colors.black54),
        ),
      ),
      const SectionTitle('Syarat Umum'),
      const _Poin([
        'Warga Negara Indonesia, memiliki KTP elektronik (NIK) dan Kartu Keluarga',
        'Memiliki usaha produktif dan layak (umumnya sudah berjalan minimal 6 bulan)',
        'Memiliki legalitas/izin usaha: NIB atau Surat Keterangan Usaha (SKU) dari desa/kelurahan',
        'Tidak sedang menerima kredit produktif lain dari perbankan (kecuali yang dikecualikan)',
        'Riwayat kredit baik (dicek melalui SLIK OJK)',
        'NPWP untuk pinjaman di atas Rp50 juta',
      ]),
      const SectionTitle('Dokumen yang Disiapkan'),
      const _Poin([
        'Fotokopi KTP pemohon & pasangan, Kartu Keluarga, surat nikah (bila menikah)',
        'NIB / SKU',
        'Pas foto & foto lokasi usaha',
        'Catatan keuangan usaha (bisa diunduh dari menu Laporan aplikasi ini)',
        'Agunan tambahan untuk KUR Kecil sesuai penilaian bank',
      ], ikon: Icons.folder_rounded),
      const SizedBox(height: 10),
      _CtaLaporan(),
      const SectionTitle('Penyalur KUR'),
      for (final p in penyalurKur) _PenyalurCard(p: p),
      const SizedBox(height: 6),
      const _SimulasiCard(),
    ]);
  }
}

class _UmiTab extends StatelessWidget {
  const _UmiTab();
  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const _Hero(
        judul: 'Pembiayaan Ultra Mikro (UMi)',
        isi: 'Program pemerintah untuk usaha ultra mikro yang belum terjangkau perbankan. Disalurkan oleh '
            'lembaga keuangan bukan bank, disertai pendampingan usaha.',
        warna: AppColors.coral,
        icon: Icons.handshake_rounded,
      ),
      const SectionTitle('Ketentuan Pokok'),
      const _InfoRow('Plafon', 'Sampai dengan Rp20 juta per debitur'),
      const _InfoRow('Penerima', 'Usaha mikro perseorangan, individu atau berkelompok'),
      const _InfoRow('Pola', 'Individu atau kelompok (tanggung renteng), angsuran ringan'),
      const _InfoRow('Kelanjutan', 'UMi Pro untuk kebutuhan di atas Rp20 juta, atau naik kelas ke KUR'),
      const SectionTitle('Syarat Umum'),
      const _Poin([
        'Warga Negara Indonesia dengan KTP elektronik (NIK)',
        'Memiliki usaha mikro yang sedang berjalan',
        'Tidak sedang dibiayai KUR atau program kredit pemerintah lainnya',
        'Bersedia mengikuti pendampingan usaha',
        'Untuk Pegadaian: usia & jaminan sesuai ketentuan Pegadaian (mis. BPKB/emas)',
        'Untuk PNM Mekaar: perempuan prasejahtera pelaku usaha ultra mikro, tergabung dalam kelompok',
      ]),
      const SectionTitle('Penyalur UMi'),
      for (final p in penyalurUmi) _PenyalurCard(p: p),
      const SizedBox(height: 6),
      const _SimulasiCard(plafonAwal: 5000000, tenorAwal: 12, bungaAwal: 18),
      const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text(
          'Suku bunga/margin UMi ditetapkan oleh masing-masing lembaga penyalur. Angka simulasi hanyalah contoh.',
          style: TextStyle(fontSize: 11.5, color: Colors.black54),
        ),
      ),
    ]);
  }
}

// ---------------------------------------------------------------------------
class _Hero extends StatelessWidget {
  final String judul;
  final String isi;
  final Color warna;
  final IconData icon;
  const _Hero({required this.judul, required this.isi, required this.warna, required this.icon});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(18)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: Colors.white, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(judul, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
              const SizedBox(height: 6),
              Text(isi, style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35)),
            ]),
          ),
        ]),
      );
}

class _JenisTable extends StatelessWidget {
  const _JenisTable();
  @override
  Widget build(BuildContext context) {
    Widget row(String a, String b, String c, {bool h = false}) => Container(
          color: h ? AppColors.blue : null,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            Expanded(flex: 3, child: Text(a, style: TextStyle(fontWeight: FontWeight.w800, color: h ? Colors.white : AppColors.brown))),
            Expanded(flex: 4, child: Text(b, style: TextStyle(fontWeight: h ? FontWeight.w800 : FontWeight.w500, color: h ? Colors.white : AppColors.brown))),
            Expanded(flex: 2, child: Text(c, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w800, color: h ? Colors.white : AppColors.coral))),
          ]),
        );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        row('Jenis', 'Plafon', 'Bunga', h: true),
        row('Super Mikro', 's.d. Rp10 juta', '3%'),
        const Divider(height: 1),
        row('Mikro', '> Rp10 juta - Rp100 juta', 'mulai 6%'),
        const Divider(height: 1),
        row('Kecil', '> Rp100 juta - Rp500 juta', 'mulai 6%'),
      ]),
    );
  }
}

class _Poin extends StatelessWidget {
  final List<String> items;
  final IconData ikon;
  const _Poin(this.items, {this.ikon = Icons.check_circle_rounded});
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            for (final i in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(ikon, size: 16, color: AppColors.income)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(i, style: const TextStyle(fontSize: 13, height: 1.3))),
                ]),
              ),
          ]),
        ),
      );
}

class _InfoRow extends StatelessWidget {
  final String k;
  final String v;
  const _InfoRow(this.k, this.v);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 90, child: Text(k, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.coral))),
              Expanded(child: Text(v)),
            ]),
          ),
        ),
      );
}

class _CtaLaporan extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.blueLight,
        child: ListTile(
          leading: const Icon(Icons.task_alt_rounded, color: AppColors.blue),
          title: const Text('Siapkan laporan keuangan', style: TextStyle(fontWeight: FontWeight.w800)),
          subtitle: const Text('Bank menilai kelayakan dari catatan usaha. Unduh Laba Rugi & Buku Kas dari sini.'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LaporanScreen())),
        ),
      );
}

class _PenyalurCard extends StatelessWidget {
  final Penyalur p;
  const _PenyalurCard({required this.p});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: ListTile(
            onTap: () => bukaSitus(context, p.url),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: p.warna,
              child: Text(
                p.nama.replaceAll('Bank ', '').replaceAll('PT. ', '').substring(0, 1),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
              ),
            ),
            title: Text(p.nama, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(p.ket, style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.open_in_new_rounded, size: 18, color: AppColors.blue),
          ),
        ),
      );
}

/// Simulasi angsuran (metode bunga efektif/anuitas & flat)
class _SimulasiCard extends StatefulWidget {
  final double plafonAwal;
  final int tenorAwal;
  final double bungaAwal;
  const _SimulasiCard({this.plafonAwal = 50000000, this.tenorAwal = 24, this.bungaAwal = 6});
  @override
  State<_SimulasiCard> createState() => _SimulasiCardState();
}

class _SimulasiCardState extends State<_SimulasiCard> {
  late final plafon = TextEditingController(text: angka(widget.plafonAwal));
  late final tenor = TextEditingController(text: '${widget.tenorAwal}');
  late final bunga = TextEditingController(text: angka(widget.bungaAwal));

  @override
  Widget build(BuildContext context) {
    final pokok = parseAngka(plafon.text);
    final n = parseAngka(tenor.text).round();
    final r = parseAngka(bunga.text) / 100 / 12;
    double efektif = 0, flat = 0;
    if (pokok > 0 && n > 0) {
      efektif = r == 0 ? pokok / n : pokok * r / (1 - math.pow(1 + r, -n));
      flat = pokok / n + pokok * (parseAngka(bunga.text) / 100) / 12;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.calculate_rounded, color: AppColors.coral),
            SizedBox(width: 8),
            Text('Simulasi Angsuran', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
          ]),
          const SizedBox(height: 12),
          UangField(controller: plafon, label: 'Jumlah pinjaman', onChanged: (_) => setState(() {})),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: AngkaField(
                    controller: tenor, label: 'Tenor', suffix: 'bulan', onChanged: (_) => setState(() {}))),
            const SizedBox(width: 10),
            Expanded(
                child: AngkaField(
                    controller: bunga, label: 'Bunga', suffix: '% / thn', onChanged: (_) => setState(() {}))),
          ]),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.cream, borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Angsuran per bulan (bunga efektif)', style: TextStyle(fontSize: 12, color: Colors.black54)),
              Text(rupiah(efektif),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.blue)),
              const SizedBox(height: 4),
              Text('Total bayar ${rupiah(efektif * n)}  •  Total bunga ${rupiah(efektif * n - pokok)}',
                  style: const TextStyle(fontSize: 12)),
              const Divider(height: 18),
              Text('Pembanding metode flat: ${rupiah(flat)} / bulan',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
          const SizedBox(height: 6),
          const Text('Hasil simulasi bersifat perkiraan. Angka pasti ditentukan oleh lembaga penyalur.',
              style: TextStyle(fontSize: 11, color: Colors.black45)),
        ]),
      ),
    );
  }
}
