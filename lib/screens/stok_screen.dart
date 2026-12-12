import 'package:flutter/material.dart';

import '../db/database.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Buku Stok & Persediaan
class StokScreen extends StatefulWidget {
  const StokScreen({super.key});
  @override
  State<StokScreen> createState() => _StokScreenState();
}

class _StokScreenState extends State<StokScreen> {
  List<Map<String, Object?>> data = [];
  String cari = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await AppDb.daftarBarang(cari: cari);
    if (mounted) {
      setState(() {
        data = d;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nilai = data.fold<double>(0, (a, b) => a + toD(b['stok']) * toD(b['harga_beli']));
    final menipis = data.where((b) => toD(b['stok']) <= toD(b['stok_minimum'])).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Stok & Persediaan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const BarangForm()));
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text('Barang'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(children: [
            Expanded(
                child: StatCard(
                    label: 'Nilai persediaan',
                    value: rupiah(nilai),
                    icon: Icons.inventory_2_rounded,
                    color: AppColors.blue,
                    bg: AppColors.blueLight)),
            const SizedBox(width: 10),
            Expanded(
                child: StatCard(
                    label: 'Stok menipis',
                    value: '$menipis barang',
                    icon: Icons.warning_amber_rounded,
                    color: menipis > 0 ? AppColors.coral : AppColors.income,
                    bg: menipis > 0 ? AppColors.coralLight : AppColors.incomeLight)),
          ]),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(hintText: 'Cari nama / kode barang', prefixIcon: Icon(Icons.search)),
            onChanged: (v) {
              cari = v;
              _load();
            },
          ),
          const SizedBox(height: 10),
          if (loading)
            const Center(child: Padding(padding: EdgeInsets.all(30), child: CircularProgressIndicator()))
          else if (data.isEmpty)
            const EmptyState(
                icon: Icons.inventory_2_outlined,
                text: 'Belum ada barang',
                sub: 'Tambahkan barang dagangan / bahan baku beserta stok awalnya.')
          else
            for (final b in data) ...[
              _BarangCard(
                b: b,
                onTap: () async {
                  await Navigator.push(
                      context, MaterialPageRoute(builder: (_) => BarangDetail(id: b['id'] as int)));
                  _load();
                },
              ),
              const SizedBox(height: 8),
            ],
        ],
      ),
    );
  }
}

class _BarangCard extends StatelessWidget {
  final Map<String, Object?> b;
  final VoidCallback onTap;
  const _BarangCard({required this.b, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final stok = toD(b['stok']);
    final low = stok <= toD(b['stok_minimum']);
    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: low ? AppColors.coralLight : AppColors.blueLight,
          child: Icon(Icons.inventory_2_rounded, color: low ? AppColors.coral : AppColors.blue),
        ),
        title: Text(b['nama'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
            '${(b['kode'] as String?)?.isNotEmpty == true ? '${b['kode']}  •  ' : ''}'
            'Beli ${rupiah(toD(b['harga_beli']))}  •  Jual ${rupiah(toD(b['harga_jual']))}',
            style: const TextStyle(fontSize: 12)),
        trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${angka(stok)} ${b['satuan'] ?? ''}',
              style: TextStyle(fontWeight: FontWeight.w800, color: low ? AppColors.coral : AppColors.brown)),
          if (low) const Chip2('Menipis', color: AppColors.coral, bg: AppColors.coralLight),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class BarangForm extends StatefulWidget {
  final Map<String, Object?>? data;
  const BarangForm({super.key, this.data});
  @override
  State<BarangForm> createState() => _BarangFormState();
}

class _BarangFormState extends State<BarangForm> {
  final form = GlobalKey<FormState>();
  late final kode = TextEditingController(text: widget.data?['kode'] as String? ?? '');
  late final nama = TextEditingController(text: widget.data?['nama'] as String? ?? '');
  late final satuan = TextEditingController(text: widget.data?['satuan'] as String? ?? 'pcs');
  late final beli = TextEditingController(text: _f(widget.data?['harga_beli']));
  late final jual = TextEditingController(text: _f(widget.data?['harga_jual']));
  late final awal = TextEditingController(text: _f(widget.data?['stok_awal']));
  late final minimum = TextEditingController(text: _f(widget.data?['stok_minimum']));

  static String _f(Object? v) => v == null || toD(v) == 0 ? '' : angka(toD(v));

  @override
  Widget build(BuildContext context) {
    final edit = widget.data != null;
    return Scaffold(
      appBar: AppBar(title: Text(edit ? 'Ubah Barang' : 'Tambah Barang')),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          TextFormField(
            controller: nama,
            decoration: const InputDecoration(labelText: 'Nama barang / bahan baku *'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: TextFormField(controller: kode, decoration: const InputDecoration(labelText: 'Kode (opsional)'))),
            const SizedBox(width: 10),
            Expanded(
                child: TextFormField(
                    controller: satuan, decoration: const InputDecoration(labelText: 'Satuan (kg, pcs, botol)'))),
          ]),
          const SizedBox(height: 12),
          UangField(controller: beli, label: 'Harga beli / modal per satuan', wajib: false),
          const SizedBox(height: 12),
          UangField(controller: jual, label: 'Harga jual per satuan', wajib: false),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: AngkaField(controller: awal, label: 'Stok awal')),
            const SizedBox(width: 10),
            Expanded(child: AngkaField(controller: minimum, label: 'Stok minimum')),
          ]),
          const Padding(
            padding: EdgeInsets.only(top: 8, left: 4),
            child: Text(
                'Stok awal = jumlah barang saat mulai memakai aplikasi. Stok minimum dipakai untuk peringatan "stok menipis".',
                style: TextStyle(fontSize: 12, color: Colors.black54)),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.save_rounded),
            label: const Text('Simpan'),
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              await AppDb.simpanBarang({
                'kode': kode.text.trim(),
                'nama': nama.text.trim(),
                'satuan': satuan.text.trim(),
                'harga_beli': parseAngka(beli.text),
                'harga_jual': parseAngka(jual.text),
                'stok_awal': parseAngka(awal.text),
                'stok_minimum': parseAngka(minimum.text),
              }, id: widget.data?['id'] as int?);
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class BarangDetail extends StatefulWidget {
  final int id;
  const BarangDetail({super.key, required this.id});
  @override
  State<BarangDetail> createState() => _BarangDetailState();
}

class _BarangDetailState extends State<BarangDetail> {
  Map<String, Object?>? b;
  double stok = 0;
  List<Map<String, Object?>> mutasi = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final x = await AppDb.barang(widget.id);
    final s = await AppDb.stokBarang(widget.id);
    final m = await AppDb.mutasiBarang(widget.id);
    if (mounted) {
      setState(() {
        b = x;
        stok = s;
        mutasi = m;
      });
    }
  }

  String _sumber(String? s) {
    switch (s) {
      case 'TRANSAKSI':
        return 'Buku Kas';
      case 'PIUTANG':
        return 'Penjualan kredit';
      case 'UTANG':
        return 'Pembelian kredit';
      default:
        return 'Penyesuaian manual';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (b == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final satuan = (b!['satuan'] as String?) ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(b!['nama'] as String), actions: [
        IconButton(
          icon: const Icon(Icons.edit_rounded),
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => BarangForm(data: b)));
            _load();
          },
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            final ok = await konfirmasi(context, 'Hapus barang?',
                'Riwayat mutasi stok barang ini juga akan terhapus. Transaksi kas tetap tersimpan.');
            if (!ok) return;
            await AppDb.hapusBarang(widget.id);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Stok saat ini', style: TextStyle(color: Colors.black54)),
              Text('${angka(stok)} $satuan',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.blue)),
              const SizedBox(height: 6),
              Text('Nilai persediaan: ${rupiah(stok * toD(b!['harga_beli']))}'),
              Text('Stok awal: ${angka(toD(b!['stok_awal']))} $satuan  •  Minimum: ${angka(toD(b!['stok_minimum']))} $satuan',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.income),
              onPressed: () => _mutasi('MASUK'),
              icon: const Icon(Icons.add_box_rounded),
              label: const Text('Barang Masuk'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
              onPressed: () => _mutasi('KELUAR'),
              icon: const Icon(Icons.indeterminate_check_box_rounded),
              label: const Text('Barang Keluar'),
            ),
          ),
        ]),
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
              'Tombol di atas untuk mutasi tanpa uang (produksi, rusak, hilang, retur, koreksi). '
              'Untuk jual/beli, catat dari Pemasukan/Pengeluaran agar kas & stok tercatat bersamaan.',
              style: TextStyle(fontSize: 12, color: Colors.black54)),
        ),
        const SectionTitle('Riwayat Barang Masuk / Keluar'),
        if (mutasi.isEmpty)
          const Text('Belum ada mutasi.')
        else
          Card(
            child: Column(children: [
              for (var i = 0; i < mutasi.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                Builder(builder: (_) {
                  final m = mutasi[i];
                  final masuk = m['jenis'] == 'MASUK';
                  return ListTile(
                    dense: true,
                    leading: Icon(masuk ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                        color: masuk ? AppColors.income : AppColors.coral),
                    title: Text((m['keterangan'] as String?)?.isNotEmpty == true
                        ? m['keterangan'] as String
                        : (masuk ? 'Barang masuk' : 'Barang keluar')),
                    subtitle: Text('${tgl(m['tanggal'] as String)}  •  ${_sumber(m['sumber'] as String?)}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${masuk ? '+' : '-'}${angka(toD(m['qty']))}',
                          style: TextStyle(
                              fontWeight: FontWeight.w800, color: masuk ? AppColors.income : AppColors.coral)),
                      if (m['sumber'] == 'MANUAL')
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () async {
                            if (await konfirmasi(context, 'Hapus mutasi?', 'Stok akan dihitung ulang.')) {
                              await AppDb.hapusMutasi(m['id'] as int);
                              _load();
                            }
                          },
                        ),
                    ]),
                  );
                }),
              ]
            ]),
          ),
      ]),
    );
  }

  Future<void> _mutasi(String jenis) async {
    final qty = TextEditingController();
    final ket = TextEditingController();
    DateTime tanggal = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(jenis == 'MASUK' ? 'Barang Masuk' : 'Barang Keluar'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TanggalField(value: tanggal, onChanged: (d) => setS(() => tanggal = d)),
              const SizedBox(height: 10),
              AngkaField(controller: qty, label: 'Jumlah', suffix: b!['satuan'] as String?),
              const SizedBox(height: 10),
              TextField(
                controller: ket,
                decoration: InputDecoration(
                    labelText: 'Keterangan',
                    hintText: jenis == 'MASUK' ? 'mis. hasil produksi' : 'mis. rusak / sampel'),
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok != true || parseAngka(qty.text) <= 0) return;
    await AppDb.tambahMutasiManual(
      barangId: widget.id,
      tanggal: dbDate(tanggal),
      jenis: jenis,
      qty: parseAngka(qty.text),
      harga: toD(b!['harga_beli']),
      keterangan: ket.text.trim(),
    );
    _load();
  }
}
