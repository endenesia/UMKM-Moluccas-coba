import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import '../widgets/common.dart';

class InfoLayanan {
  final String judul;
  final String singkatan;
  final String deskripsi;
  final String url;
  final String namaSitus;
  final IconData icon;
  final Color warna;
  final List<String> manfaat;
  final List<String> syarat;
  final List<String> langkah;
  const InfoLayanan({
    required this.judul,
    required this.singkatan,
    required this.deskripsi,
    required this.url,
    required this.namaSitus,
    required this.icon,
    required this.warna,
    required this.manfaat,
    required this.syarat,
    required this.langkah,
  });
}

/// Membuka situs resmi di browser HP
Future<void> bukaSitus(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    pesan(context, 'Tidak dapat membuka $url', error: true);
  }
}

const daftarLegalitas = <InfoLayanan>[
  InfoLayanan(
    judul: 'Nomor Induk Berusaha (NIB)',
    singkatan: 'NIB',
    deskripsi: 'Identitas resmi pelaku usaha yang diterbitkan lewat sistem OSS (Online Single Submission).',
    url: 'https://oss.go.id/id',
    namaSitus: 'oss.go.id',
    icon: Icons.badge_rounded,
    warna: AppColors.blue,
    manfaat: [
      'Bukti usaha legal & terdaftar di pemerintah',
      'Syarat pengajuan KUR, sertifikat halal, BPOM, dan izin lainnya',
      'Berlaku juga sebagai Angka Pengenal Importir dan akses kepabeanan',
      'Gratis, diurus sendiri secara online',
    ],
    syarat: [
      'KTP elektronik (NIK) pemilik usaha',
      'Email dan nomor HP aktif',
      'Alamat lokasi usaha',
      'Jenis kegiatan usaha (kode KBLI)',
      'Perkiraan modal usaha dan jumlah tenaga kerja',
    ],
    langkah: [
      'Buka oss.go.id lalu pilih Daftar',
      'Pilih jenis pelaku usaha: UMK Orang Perseorangan',
      'Aktivasi akun dari email, lalu login',
      'Isi data usaha & pilih KBLI sesuai kegiatan',
      'Setujui pernyataan mandiri, NIB terbit dan bisa diunduh',
    ],
  ),
  InfoLayanan(
    judul: 'Nomor Pokok Wajib Pajak (NPWP)',
    singkatan: 'NPWP',
    deskripsi: 'Identitas perpajakan. Pendaftaran dan layanan pajak kini melalui portal Coretax DJP.',
    url: 'https://coretaxdjp.pajak.go.id/home-portal/en-US/',
    namaSitus: 'coretaxdjp.pajak.go.id',
    icon: Icons.receipt_rounded,
    warna: AppColors.brown,
    manfaat: [
      'Bagi orang pribadi, NIK berfungsi sebagai NPWP',
      'Bisa memakai skema PPh Final UMKM (tarif ringan dari omzet) sesuai ketentuan',
      'Dibutuhkan untuk tender, kerja sama usaha, dan pengajuan kredit',
    ],
    syarat: [
      'KTP elektronik (NIK) & Kartu Keluarga',
      'Email dan nomor HP aktif',
      'Untuk badan usaha: akta pendirian & NIB',
    ],
    langkah: [
      'Buka portal Coretax DJP',
      'Pilih Daftar / aktivasi akun dengan NIK',
      'Lengkapi profil wajib pajak & data usaha',
      'Laporkan omzet setiap bulan dan SPT tahunan',
      'Cek ketentuan tarif terbaru di Coretax atau KPP terdekat',
    ],
  ),
  InfoLayanan(
    judul: 'Sertifikat / Izin Edar BPOM',
    singkatan: 'BPOM',
    deskripsi: 'Izin edar (MD) untuk pangan olahan, kosmetik, obat tradisional yang diedarkan lebih luas.',
    url: 'https://e-sertifikasi.pom.go.id/',
    namaSitus: 'e-sertifikasi.pom.go.id',
    icon: Icons.health_and_safety_rounded,
    warna: AppColors.income,
    manfaat: [
      'Produk dipercaya konsumen & bisa masuk swalayan / ritel modern',
      'Syarat pemasaran antarprovinsi dan ekspor',
      'Bukti produk aman dan bermutu',
    ],
    syarat: [
      'NIB yang sesuai KBLI produksi',
      'Denah & foto sarana produksi',
      'Komposisi bahan, proses produksi, desain label/kemasan',
      'Hasil uji laboratorium produk (bila diminta)',
      'Catatan: pangan risiko rendah skala rumah tangga cukup SPP-IRT melalui OSS',
    ],
    langkah: [
      'Buka e-sertifikasi.pom.go.id & buat akun perusahaan',
      'Ajukan pemeriksaan sarana produksi',
      'Daftarkan produk & unggah dokumen',
      'Bayar PNBP sesuai tagihan',
      'Pantau proses hingga izin edar terbit',
    ],
  ),
  InfoLayanan(
    judul: 'Sertifikat Halal',
    singkatan: 'Halal',
    deskripsi: 'Sertifikat halal dari BPJPH melalui sistem SIHALAL. Tersedia jalur gratis (self declare) bagi usaha mikro & kecil tertentu.',
    url: 'https://ptsp.halal.go.id/login',
    namaSitus: 'ptsp.halal.go.id',
    icon: Icons.verified_rounded,
    warna: AppColors.coral,
    manfaat: [
      'Memenuhi kewajiban sertifikasi halal produk makanan & minuman',
      'Meningkatkan kepercayaan konsumen',
      'Memperluas pasar, termasuk ritel modern & ekspor',
    ],
    syarat: [
      'NIB',
      'Daftar produk & bahan yang digunakan',
      'Proses produksi halal (alur produksi)',
      'Penyelia halal / pendamping PPH (jalur self declare)',
      'Self declare: produk tidak berisiko, bahan sudah pasti halal, proses sederhana',
    ],
    langkah: [
      'Buka ptsp.halal.go.id & buat akun pelaku usaha',
      'Lengkapi data usaha & pilih jalur (reguler / self declare)',
      'Isi data produk dan bahan',
      'Verifikasi oleh pendamping PPH atau audit LPH',
      'Sertifikat halal terbit dan bisa diunduh',
    ],
  ),
];

class LegalitasScreen extends StatelessWidget {
  const LegalitasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Legalitas UMKM')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(16)),
          child: const Row(children: [
            Icon(Icons.shield_rounded, color: Colors.white, size: 34),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Usaha legal lebih mudah dapat modal, masuk pasar modern, dan dipercaya pembeli. '
                'Ketuk menu untuk langsung membuka situs resmi pemerintah.',
                style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35),
              ),
            ),
          ]),
        ),
        const SectionTitle('Urutan yang disarankan'),
        const Text('1. NIB  →  2. NPWP  →  3. Sertifikat Halal  →  4. BPOM (bila produk olahan diedarkan luas)',
            style: TextStyle(fontSize: 12.5)),
        const SizedBox(height: 12),
        for (final l in daftarLegalitas) ...[
          LayananCard(info: l),
          const SizedBox(height: 12),
        ],
        const Text(
          'Semua layanan di atas adalah situs resmi pemerintah. Jangan memberikan data/uang kepada pihak '
          'yang mengaku bisa "mengurus cepat" tanpa dasar resmi.',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ]),
    );
  }
}

class LayananCard extends StatefulWidget {
  final InfoLayanan info;
  const LayananCard({super.key, required this.info});
  @override
  State<LayananCard> createState() => _LayananCardState();
}

class _LayananCardState extends State<LayananCard> {
  bool buka = false;

  @override
  Widget build(BuildContext context) {
    final i = widget.info;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(
          onTap: () => bukaSitus(context, i.url),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: i.warna.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(i.icon, color: i.warna, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(i.judul, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(i.deskripsi, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.3)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.link_rounded, size: 14, color: i.warna),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(i.namaSitus,
                          style: TextStyle(fontSize: 12, color: i.warna, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                ]),
              ),
              Icon(Icons.open_in_new_rounded, color: i.warna),
            ]),
          ),
        ),
        Container(
          color: AppColors.cream,
          child: Row(children: [
            Expanded(
              child: TextButton.icon(
                onPressed: () => setState(() => buka = !buka),
                icon: Icon(buka ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                label: Text(buka ? 'Tutup info' : 'Syarat & langkah'),
              ),
            ),
            Expanded(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: i.warna),
                onPressed: () => bukaSitus(context, i.url),
                icon: const Icon(Icons.open_in_browser_rounded),
                label: Text('Buka ${i.singkatan}'),
              ),
            ),
          ]),
        ),
        if (buka)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _list('Manfaat', i.manfaat, Icons.check_circle_rounded, AppColors.income),
              _list('Persyaratan umum', i.syarat, Icons.description_rounded, AppColors.blue),
              _list('Langkah singkat', i.langkah, Icons.arrow_right_rounded, AppColors.coral, nomor: true),
            ]),
          ),
      ]),
    );
  }

  Widget _list(String t, List<String> items, IconData ic, Color c, {bool nomor = false}) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          for (var k = 0; k < items.length; k++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                nomor
                    ? SizedBox(
                        width: 20,
                        child: Text('${k + 1}.', style: TextStyle(color: c, fontWeight: FontWeight.w800)))
                    : Padding(padding: const EdgeInsets.only(right: 6, top: 2), child: Icon(ic, size: 14, color: c)),
                Expanded(child: Text(items[k], style: const TextStyle(fontSize: 12.5, height: 1.3))),
              ]),
            ),
        ]),
      );
}
