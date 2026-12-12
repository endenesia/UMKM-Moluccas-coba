import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../db/database.dart';
import '../theme.dart';
import '../utils/files.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

const kabKotaMaluku = [
  'Kota Ambon',
  'Kota Tual',
  'Kabupaten Maluku Tengah',
  'Kabupaten Maluku Tenggara',
  'Kabupaten Kepulauan Tanimbar',
  'Kabupaten Maluku Barat Daya',
  'Kabupaten Kepulauan Aru',
  'Kabupaten Buru',
  'Kabupaten Buru Selatan',
  'Kabupaten Seram Bagian Barat',
  'Kabupaten Seram Bagian Timur',
];

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});
  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final form = GlobalKey<FormState>();
  final nama = TextEditingController();
  final pemilik = TextEditingController();
  final jenis = TextEditingController();
  final alamat = TextEditingController();
  final telp = TextEditingController();
  final nib = TextEditingController();
  final npwp = TextEditingController();
  final saldo = TextEditingController();
  String kab = kabKotaMaluku.first;
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pr = await AppDb.profil();
    nama.text = (pr['nama_usaha'] as String?) ?? '';
    pemilik.text = (pr['pemilik'] as String?) ?? '';
    jenis.text = (pr['jenis_usaha'] as String?) ?? '';
    alamat.text = (pr['alamat'] as String?) ?? '';
    telp.text = (pr['telepon'] as String?) ?? '';
    nib.text = (pr['nib'] as String?) ?? '';
    npwp.text = (pr['npwp'] as String?) ?? '';
    final s = toD(pr['saldo_awal_kas']);
    saldo.text = s == 0 ? '' : angka(s);
    final k = pr['kabupaten'] as String?;
    if (mounted) {
      setState(() {
        kab = kabKotaMaluku.contains(k) ? k! : kabKotaMaluku.first;
        loaded = true;
      });
    }
  }

  Future<void> _simpan() async {
    await AppDb.simpanProfil({
      'nama_usaha': nama.text.trim().isEmpty ? 'Usaha Saya' : nama.text.trim(),
      'pemilik': pemilik.text.trim(),
      'jenis_usaha': jenis.text.trim(),
      'alamat': alamat.text.trim(),
      'kabupaten': kab,
      'telepon': telp.text.trim(),
      'nib': nib.text.trim(),
      'npwp': npwp.text.trim(),
      'saldo_awal_kas': parseAngka(saldo.text),
    });
    if (mounted) pesan(context, 'Profil usaha tersimpan');
  }

  Future<void> _cadangkan() async {
    try {
      final tmp = await getTemporaryDirectory();
      final stamp = DateFormat('yyyyMMdd').format(DateTime.now());
      final f = await AppDb.salinDatabaseKe(p.join(tmp.path, 'cadangan.db'));
      final hasil = await simpanKeHP('Cadangan_UMKM_Moluccas_$stamp.db', await f.readAsBytes(), subfolder: 'Cadangan');
      if (mounted) await tampilkanFileTersimpan(context, hasil, judul: 'Cadangan data berhasil dibuat');
    } catch (e) {
      if (mounted) pesan(context, 'Gagal membuat cadangan: $e', error: true);
    }
  }

  Future<void> _pulihkan() async {
    final ok = await konfirmasi(context, 'Pulihkan data?',
        'Semua data di HP ini akan DIGANTI dengan isi file cadangan yang Anda pilih.',
        ya: 'Pilih file', warna: AppColors.blue);
    if (!ok) return;
    final r = await FilePicker.platform.pickFiles(type: FileType.any);
    final path = r?.files.single.path;
    if (path == null) return;
    final err = await AppDb.pulihkanDari(path);
    if (!mounted) return;
    if (err != null) {
      pesan(context, err, error: true);
    } else {
      pesan(context, 'Data berhasil dipulihkan');
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          const SectionTitle('Profil Usaha (tampil di kop laporan)'),
          TextFormField(controller: nama, decoration: const InputDecoration(labelText: 'Nama usaha')),
          const SizedBox(height: 10),
          TextFormField(controller: pemilik, decoration: const InputDecoration(labelText: 'Nama pemilik')),
          const SizedBox(height: 10),
          TextFormField(controller: jenis, decoration: const InputDecoration(labelText: 'Jenis usaha (mis. kuliner, kerajinan)')),
          const SizedBox(height: 10),
          TextFormField(controller: alamat, decoration: const InputDecoration(labelText: 'Alamat usaha')),
          const SizedBox(height: 10),
          PilihanField<String>(
            label: 'Kabupaten / Kota',
            value: kab,
            items: [for (final k in kabKotaMaluku) DropdownMenuItem(value: k, child: Text(k))],
            onChanged: (v) => setState(() => kab = v ?? kab),
          ),
          const SizedBox(height: 10),
          TextFormField(
              controller: telp,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'No. HP / WhatsApp')),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: TextFormField(controller: nib, decoration: const InputDecoration(labelText: 'NIB'))),
            const SizedBox(width: 10),
            Expanded(child: TextFormField(controller: npwp, decoration: const InputDecoration(labelText: 'NPWP / NIK'))),
          ]),
          const SizedBox(height: 10),
          UangField(
            controller: saldo,
            label: 'Saldo awal kas',
            wajib: false,
            helper: 'Jumlah uang tunai usaha saat pertama kali memakai aplikasi.',
          ),
          const SizedBox(height: 14),
          FilledButton.icon(onPressed: _simpan, icon: const Icon(Icons.save_rounded), label: const Text('Simpan Profil')),

          const SectionTitle('Data & Cadangan'),
          Card(
            child: Column(children: [
              const ListTile(
                leading: Icon(Icons.phone_android_rounded, color: AppColors.blue),
                title: Text('Database tersimpan di HP ini', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('Tanpa server / internet. Data hilang jika aplikasi dihapus, '
                    'jadi buat cadangan secara rutin dan simpan di tempat lain (Google Drive, WhatsApp, laptop).'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.backup_rounded, color: AppColors.income),
                title: const Text('Cadangkan data'),
                subtitle: const Text('Simpan salinan database (.db) ke HP lalu bagikan'),
                onTap: _cadangkan,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.restore_rounded, color: AppColors.blue),
                title: const Text('Pulihkan data'),
                subtitle: const Text('Ambil kembali data dari file cadangan'),
                onTap: _pulihkan,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.auto_awesome_rounded, color: AppColors.coral),
                title: const Text('Isi data contoh'),
                subtitle: const Text('Untuk mencoba semua fitur (toko rempah di Ambon)'),
                onTap: () async {
                  final ok = await konfirmasi(context, 'Isi data contoh?',
                      'Data contoh akan ditambahkan ke data yang sudah ada. Hapus lagi dengan "Hapus semua data".',
                      ya: 'Isi', warna: AppColors.blue);
                  if (!ok) return;
                  await AppDb.isiDataContoh();
                  await _load();
                  if (context.mounted) pesan(context, 'Data contoh ditambahkan');
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.delete_forever_rounded, color: Color(0xFFC0392B)),
                title: const Text('Hapus semua data'),
                subtitle: const Text('Transaksi, barang, utang & piutang dihapus permanen'),
                onTap: () async {
                  final ok = await konfirmasi(context, 'Hapus SEMUA data?',
                      'Tindakan ini tidak bisa dibatalkan. Buat cadangan terlebih dahulu bila perlu.');
                  if (!ok) return;
                  await AppDb.hapusSemuaData();
                  await _load();
                  if (context.mounted) pesan(context, 'Semua data dihapus');
                },
              ),
            ]),
          ),
          const SectionTitle('Tentang'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset('assets/icon/app_icon.png', width: 48, height: 48),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('UMKM Moluccas', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                      Text('Versi 1.0.0', style: TextStyle(color: Colors.black54)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 10),
                const Text('Aplikasi all in one bagi UMKM di Maluku: pembukuan, legalitas, dan informasi pembiayaan.',
                    style: TextStyle(fontSize: 12.5)),
                const SizedBox(height: 6),
                Text('Lokasi database: ${Platform.isAndroid ? 'memori internal aplikasi (Android)' : 'penyimpanan aplikasi (iOS)'}',
                    style: const TextStyle(fontSize: 11.5, color: Colors.black54)),
              ]),
            ),
          ),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
