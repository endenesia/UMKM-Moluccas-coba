import 'package:flutter/material.dart';

import '../db/database.dart';
import '../reports/laporan.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'laporan_screen.dart';
import 'pengaturan_screen.dart';
import 'stok_screen.dart';
import 'transaksi_form.dart';
import 'transaksi_screen.dart';
import 'utang_piutang_screen.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onPindahTab;
  const DashboardScreen({super.key, required this.onPindahTab});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool loading = true;
  Map<String, Object?> profil = {};
  double saldo = 0, masuk = 0, keluar = 0, laba = 0;
  int stokMenipis = 0, piutangJt = 0, utangJt = 0;
  double sisaPiutang = 0, sisaUtang = 0;
  List<Map<String, Object?>> terakhir = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = Periode.bulan(DateTime.now());
    final pr = await AppDb.profil();
    final s = await AppDb.saldoKas();
    final m = await AppDb.totalKas(jenis: 'MASUK', dari: p.dari, sampai: p.sampai);
    final k = await AppDb.totalKas(jenis: 'KELUAR', dari: p.dari, sampai: p.sampai);
    final lr = await hitungLabaRugi(p);
    final brg = await AppDb.daftarBarang();
    final pj = await AppDb.jumlahJatuhTempo('piutang');
    final uj = await AppDb.jumlahJatuhTempo('utang');
    final sp = await AppDb.sisaUtangPiutang('piutang');
    final su = await AppDb.sisaUtangPiutang('utang');
    final t = await AppDb.daftarTransaksi();
    if (!mounted) return;
    setState(() {
      profil = pr;
      saldo = s;
      masuk = m;
      keluar = k;
      laba = lr.labaBersih;
      stokMenipis = brg.where((b) => toD(b['stok']) <= toD(b['stok_minimum'])).length;
      piutangJt = pj;
      utangJt = uj;
      sisaPiutang = sp;
      sisaUtang = su;
      terakhir = t.take(5).toList();
      loading = false;
    });
  }

  Future<void> _go(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ---------------- HEADER ----------------
          Container(
            padding: EdgeInsets.fromLTRB(20, top + 14, 12, 24),
            decoration: const BoxDecoration(
              color: AppColors.blue,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.coral,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.storefront_rounded, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('UMKM Moluccas',
                        style: TextStyle(color: Color(0xFFC9D6E6), fontSize: 12, fontWeight: FontWeight.w600)),
                    Text((profil['nama_usaha'] as String?) ?? 'Usaha Saya',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  ]),
                ),
                IconButton(
                  tooltip: 'Pengaturan',
                  onPressed: () => _go(const PengaturanScreen()),
                  icon: const Icon(Icons.settings_rounded, color: Colors.white),
                ),
              ]),
              const SizedBox(height: 18),
              const Text('Saldo Kas Saat Ini', style: TextStyle(color: Color(0xFFC9D6E6))),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(loading ? '...' : rupiah(saldo),
                    style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(
                    child: _quick(Icons.add_circle_rounded, 'Pemasukan', AppColors.income,
                        () => _go(const TransaksiForm(jenis: 'MASUK')))),
                const SizedBox(width: 8),
                Expanded(
                    child: _quick(Icons.remove_circle_rounded, 'Pengeluaran', AppColors.coral,
                        () => _go(const TransaksiForm(jenis: 'KELUAR')))),
                const SizedBox(width: 8),
                Expanded(
                    child: _quick(Icons.inventory_2_rounded, 'Stok', AppColors.blue,
                        () => _go(const StokScreen()))),
                const SizedBox(width: 8),
                Expanded(
                    child: _quick(Icons.picture_as_pdf_rounded, 'Laporan', AppColors.brown,
                        () => _go(const LaporanScreen()))),
              ]),
            ]),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SectionTitle('Ringkasan ${namaBulan(DateTime.now())}'),
              Row(children: [
                Expanded(
                    child: StatCard(
                        label: 'Kas Masuk',
                        value: rupiah(masuk),
                        icon: Icons.south_west_rounded,
                        color: AppColors.income,
                        bg: AppColors.incomeLight,
                        onTap: () => _go(const TransaksiScreen(initialTab: 0)))),
                const SizedBox(width: 10),
                Expanded(
                    child: StatCard(
                        label: 'Kas Keluar',
                        value: rupiah(keluar),
                        icon: Icons.north_east_rounded,
                        color: AppColors.coral,
                        bg: AppColors.coralLight,
                        onTap: () => _go(const TransaksiScreen(initialTab: 1)))),
              ]),
              const SizedBox(height: 10),
              StatCard(
                label: laba >= 0 ? 'Laba bersih bulan ini (dari Laporan Laba Rugi)' : 'Rugi bersih bulan ini',
                value: rupiah(laba),
                icon: laba >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: laba >= 0 ? AppColors.income : AppColors.coral,
                bg: laba >= 0 ? AppColors.incomeLight : AppColors.coralLight,
                onTap: () => _go(const LaporanScreen()),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                    child: StatCard(
                        label: 'Piutang belum tertagih',
                        value: rupiah(sisaPiutang),
                        icon: Icons.request_quote_rounded,
                        color: AppColors.blue,
                        bg: AppColors.blueLight,
                        onTap: () => _go(const UtangPiutangScreen(tabel: 'piutang')))),
                const SizedBox(width: 10),
                Expanded(
                    child: StatCard(
                        label: 'Utang belum dibayar',
                        value: rupiah(sisaUtang),
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.brown,
                        bg: AppColors.creamDark,
                        onTap: () => _go(const UtangPiutangScreen(tabel: 'utang')))),
              ]),

              if (stokMenipis + piutangJt + utangJt > 0) ...[
                const SectionTitle('Perlu Perhatian'),
                if (stokMenipis > 0)
                  _alert(Icons.inventory_rounded, '$stokMenipis barang stoknya menipis',
                      'Segera belanja/produksi ulang', () => _go(const StokScreen())),
                if (piutangJt > 0)
                  _alert(Icons.alarm_rounded, '$piutangJt piutang sudah jatuh tempo',
                      'Tagih pelanggan Anda', () => _go(const UtangPiutangScreen(tabel: 'piutang'))),
                if (utangJt > 0)
                  _alert(Icons.warning_amber_rounded, '$utangJt utang sudah jatuh tempo',
                      'Jadwalkan pembayaran ke supplier', () => _go(const UtangPiutangScreen(tabel: 'utang'))),
              ],

              const SectionTitle('Menu Utama'),
              SizedBox(
                height: 150,
                child: Row(children: [
                  Expanded(
                    child: MenuCard(
                      icon: Icons.menu_book_rounded,
                      title: 'Pembukuan',
                      subtitle: 'Kas, stok, utang piutang, laporan',
                      color: AppColors.blue,
                      onTap: () => widget.onPindahTab(1),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MenuCard(
                      icon: Icons.verified_rounded,
                      title: 'Legalitas',
                      subtitle: 'NIB, NPWP, BPOM, Halal',
                      color: AppColors.coral,
                      onTap: () => widget.onPindahTab(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: MenuCard(
                      icon: Icons.account_balance_rounded,
                      title: 'Pembiayaan',
                      subtitle: 'KUR & UMi',
                      color: AppColors.brown,
                      onTap: () => widget.onPindahTab(3),
                    ),
                  ),
                ]),
              ),

              SectionTitle('Transaksi Terakhir',
                  trailing: TextButton(
                      onPressed: () => _go(const TransaksiScreen()), child: const Text('Lihat semua'))),
              if (terakhir.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      const Text('Belum ada transaksi. Mulai catat pemasukan & pengeluaran Anda, '
                          'atau isi data contoh dari menu Pengaturan.'),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => _go(const PengaturanScreen()),
                        icon: const Icon(Icons.settings_rounded),
                        label: const Text('Buka Pengaturan'),
                      ),
                    ]),
                  ),
                )
              else
                Card(
                  child: Column(children: [
                    for (var i = 0; i < terakhir.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      TransaksiTile(t: terakhir[i]),
                    ]
                  ]),
                ),
              const SizedBox(height: 14),
              Row(children: [
                const Icon(Icons.phone_android_rounded, size: 16, color: Colors.black45),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text('Semua data tersimpan di memori HP ini (tanpa internet). '
                      'Cadangkan berkala lewat Pengaturan.',
                      style: TextStyle(fontSize: 11.5, color: Colors.black54)),
                ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _quick(IconData icon, String label, Color color, VoidCallback onTap) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(height: 4),
              Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.brown)),
            ]),
          ),
        ),
      );

  Widget _alert(IconData icon, String title, String sub, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          color: AppColors.coralLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: AppColors.coral.withValues(alpha: 0.4)),
          ),
          child: ListTile(
            onTap: onTap,
            leading: Icon(icon, color: AppColors.coral),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(sub),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
      );
}
