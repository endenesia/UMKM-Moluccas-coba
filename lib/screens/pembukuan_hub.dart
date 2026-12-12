import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/common.dart';
import 'laporan_screen.dart';
import 'rekap_screen.dart';
import 'stok_screen.dart';
import 'transaksi_form.dart';
import 'transaksi_screen.dart';
import 'utang_piutang_screen.dart';

class PembukuanHub extends StatelessWidget {
  const PembukuanHub({super.key});

  @override
  Widget build(BuildContext context) {
    void go(Widget w) => Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    return Scaffold(
      appBar: AppBar(title: const Text('Pembukuan UMKM')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.brown,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(children: [
            Icon(Icons.lightbulb_rounded, color: AppColors.coral, size: 30),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Catat setiap uang masuk & keluar. Aplikasi otomatis menyusun Buku Kas, Buku Stok, '
                'Buku Utang-Piutang, Rekap dan Laporan Laba Rugi.',
                style: TextStyle(color: Colors.white, fontSize: 12.5, height: 1.35),
              ),
            ),
          ]),
        ),
        const SectionTitle('Input Transaksi'),
        Row(children: [
          Expanded(
            child: _BigBtn(
              icon: Icons.add_circle_rounded,
              title: 'Pemasukan',
              sub: 'Penjualan tunai, pelunasan piutang',
              color: AppColors.income,
              onTap: () => go(const TransaksiForm(jenis: 'MASUK')),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _BigBtn(
              icon: Icons.remove_circle_rounded,
              title: 'Pengeluaran',
              sub: 'Bahan baku, upah, operasional',
              color: AppColors.coral,
              onTap: () => go(const TransaksiForm(jenis: 'KELUAR')),
            ),
          ),
        ]),
        const SectionTitle('Buku & Catatan'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.15,
          children: [
            MenuCard(
              icon: Icons.account_balance_wallet_rounded,
              title: 'Buku Kas',
              subtitle: 'Kas pemasukan, pengeluaran & kas umum',
              color: AppColors.blue,
              onTap: () => go(const TransaksiScreen()),
            ),
            MenuCard(
              icon: Icons.inventory_2_rounded,
              title: 'Stok & Persediaan',
              subtitle: 'Barang masuk / keluar',
              color: AppColors.blue,
              onTap: () => go(const StokScreen()),
            ),
            MenuCard(
              icon: Icons.request_quote_rounded,
              title: 'Buku Piutang',
              subtitle: 'Tagihan pelanggan belum dibayar',
              color: AppColors.coral,
              onTap: () => go(const UtangPiutangScreen(tabel: 'piutang')),
            ),
            MenuCard(
              icon: Icons.receipt_long_rounded,
              title: 'Buku Utang',
              subtitle: 'Utang ke supplier & pinjaman',
              color: AppColors.brown,
              onTap: () => go(const UtangPiutangScreen(tabel: 'utang')),
            ),
          ],
        ),
        const SectionTitle('Hasil Akhir'),
        Card(
          child: Column(children: [
            ListTile(
              leading: const CircleAvatar(
                  backgroundColor: AppColors.coralLight,
                  child: Icon(Icons.bar_chart_rounded, color: AppColors.coral)),
              title: const Text('Rekap Mingguan & Bulanan', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Selisih pendapatan dan biaya (laba/rugi)'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const RekapScreen()),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const CircleAvatar(
                  backgroundColor: AppColors.blueLight,
                  child: Icon(Icons.download_rounded, color: AppColors.blue)),
              title: const Text('Laporan & Unduh (PDF / Word / Excel)', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Laba Rugi, Operasional, Kas Umum, Utang, Piutang, Stok'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => go(const LaporanScreen()),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _BigBtn extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final Color color;
  final VoidCallback onTap;
  const _BigBtn({required this.icon, required this.title, required this.sub, required this.color, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              Text(sub, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
            ]),
          ),
        ),
      );
}
