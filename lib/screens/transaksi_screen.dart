import 'package:flutter/material.dart';

import '../db/database.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'transaksi_form.dart';

/// Buku Kas: tab Pemasukan, Pengeluaran, Semua (Buku Kas Umum)
class TransaksiScreen extends StatefulWidget {
  final int initialTab;
  const TransaksiScreen({super.key, this.initialTab = 2});
  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> with SingleTickerProviderStateMixin {
  late final TabController tab = TabController(length: 3, vsync: this, initialIndex: widget.initialTab);
  Periode periode = Periode.bulan(DateTime.now());
  String cari = '';
  List<Map<String, Object?>> data = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    tab.addListener(() {
      if (!tab.indexIsChanging) _load();
    });
    _load();
  }

  String? get _jenis => tab.index == 0 ? 'MASUK' : (tab.index == 1 ? 'KELUAR' : null);

  Future<void> _load() async {
    final d = await AppDb.daftarTransaksi(
        jenis: _jenis, dari: periode.dari, sampai: periode.sampai, cari: cari);
    if (!mounted) return;
    setState(() {
      data = d;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    double tm = 0, tk = 0;
    for (final t in data) {
      if (t['jenis'] == 'MASUK') {
        tm += toD(t['jumlah']);
      } else {
        tk += toD(t['jumlah']);
      }
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Kas'),
        bottom: TabBar(controller: tab, tabs: const [
          Tab(text: 'Pemasukan'),
          Tab(text: 'Pengeluaran'),
          Tab(text: 'Kas Umum'),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final jenis = _jenis ?? await _pilihJenis();
          if (jenis == null || !context.mounted) return;
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => TransaksiForm(jenis: jenis)));
          _load();
        },
        icon: const Icon(Icons.add),
        label: Text(tab.index == 0 ? 'Pemasukan' : tab.index == 1 ? 'Pengeluaran' : 'Transaksi'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          PeriodeBar(
              periode: periode,
              onChanged: (p) {
                periode = p;
                _load();
              }),
          const SizedBox(height: 10),
          TextField(
            decoration: const InputDecoration(
              hintText: 'Cari keterangan / kategori / barang',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) {
              cari = v;
              _load();
            },
          ),
          const SizedBox(height: 10),
          Row(children: [
            if (tab.index != 1)
              Expanded(
                  child: StatCard(
                      label: 'Total pemasukan',
                      value: rupiah(tm),
                      icon: Icons.south_west_rounded,
                      color: AppColors.income,
                      bg: AppColors.incomeLight)),
            if (tab.index == 2) const SizedBox(width: 10),
            if (tab.index != 0)
              Expanded(
                  child: StatCard(
                      label: 'Total pengeluaran',
                      value: rupiah(tk),
                      icon: Icons.north_east_rounded,
                      color: AppColors.coral,
                      bg: AppColors.coralLight)),
          ]),
          const SizedBox(height: 10),
          if (loading)
            const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()))
          else if (data.isEmpty)
            const EmptyState(
                icon: Icons.receipt_long_rounded,
                text: 'Belum ada transaksi pada periode ini',
                sub: 'Tekan tombol + untuk mencatat.')
          else
            Card(
              child: Column(children: [
                for (var i = 0; i < data.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  TransaksiTile(t: data[i], onChanged: _load),
                ]
              ]),
            ),
        ],
      ),
    );
  }

  Future<String?> _pilihJenis() => showModalBottomSheet<String>(
        context: context,
        builder: (c) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ListTile(
              leading: const Icon(Icons.add_circle_rounded, color: AppColors.income),
              title: const Text('Catat Pemasukan'),
              onTap: () => Navigator.pop(c, 'MASUK'),
            ),
            ListTile(
              leading: const Icon(Icons.remove_circle_rounded, color: AppColors.coral),
              title: const Text('Catat Pengeluaran'),
              onTap: () => Navigator.pop(c, 'KELUAR'),
            ),
          ]),
        ),
      );
}

class TransaksiTile extends StatelessWidget {
  final Map<String, Object?> t;
  final VoidCallback? onChanged;
  const TransaksiTile({super.key, required this.t, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final masuk = t['jenis'] == 'MASUK';
    final barang = t['barang_nama'] as String?;
    final ket = (t['keterangan'] as String?) ?? '';
    final sub = [
      tgl(t['tanggal'] as String),
      if (barang != null && toD(t['qty']) > 0) '$barang ${angka(toD(t['qty']))} ${t['barang_satuan'] ?? ''}',
    ].join('  •  ');
    return ListTile(
      onTap: () => _detail(context),
      leading: CircleAvatar(
        backgroundColor: masuk ? AppColors.incomeLight : AppColors.coralLight,
        child: Icon(masuk ? Icons.south_west_rounded : Icons.north_east_rounded,
            color: masuk ? AppColors.income : AppColors.coral, size: 20),
      ),
      title: Text(ket.isEmpty ? t['kategori'] as String : ket,
          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${t['kategori']}\n$sub', style: const TextStyle(fontSize: 12)),
      isThreeLine: true,
      trailing: Text('${masuk ? '+' : '-'}${rupiah(toD(t['jumlah']))}',
          style: TextStyle(
              fontWeight: FontWeight.w800, color: masuk ? AppColors.income : AppColors.coral)),
    );
  }

  void _detail(BuildContext context) {
    final otomatis = t['kategori'] == Kategori.penerimaanPinjaman;
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t['kategori'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            _row('Tanggal', tgl(t['tanggal'] as String)),
            _row('Jumlah', rupiah(toD(t['jumlah']))),
            _row('Keterangan', (t['keterangan'] as String?)?.isNotEmpty == true ? t['keterangan'] as String : '-'),
            if (t['barang_nama'] != null)
              _row('Barang', '${t['barang_nama']} (${angka(toD(t['qty']))} ${t['barang_satuan'] ?? ''})'),
            const SizedBox(height: 8),
            Text(
              otomatis
                  ? 'Transaksi ini dibuat otomatis dari Buku Utang (pinjaman). Hapus dari menu Utang.'
                  : 'Menghapus transaksi juga akan membatalkan mutasi stok / pembayaran utang-piutang yang terhubung.',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 14),
            if (!otomatis && onChanged != null)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
                  onPressed: () async {
                    final ok = await konfirmasi(c, 'Hapus transaksi?', 'Data yang dihapus tidak bisa dikembalikan.');
                    if (!ok) return;
                    await AppDb.hapusTransaksi(t['id'] as int);
                    if (c.mounted) Navigator.pop(c);
                    onChanged?.call();
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Hapus Transaksi'),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 100, child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}
