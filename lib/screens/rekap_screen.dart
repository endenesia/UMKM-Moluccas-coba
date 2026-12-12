import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../reports/laporan.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import 'laporan_screen.dart';

/// Rekap Mingguan & Bulanan: selisih pendapatan dan biaya = laba / rugi
class RekapScreen extends StatefulWidget {
  const RekapScreen({super.key});
  @override
  State<RekapScreen> createState() => _RekapScreenState();
}

class _Bagian {
  final String label;
  final LabaRugi lr;
  _Bagian(this.label, this.lr);
}

class _RekapScreenState extends State<RekapScreen> {
  Periode periode = Periode.bulan(DateTime.now());
  LabaRugi? total;
  List<_Bagian> bagian = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<(String, Periode)> _pecah(Periode p) {
    final out = <(String, Periode)>[];
    final hari = p.selesai.difference(p.mulai).inDays + 1;
    if (p.jenis == JenisPeriode.tahunan || hari > 62) {
      var d = DateTime(p.mulai.year, p.mulai.month, 1);
      while (!d.isAfter(p.selesai)) {
        final b = Periode.bulan(d);
        final s = b.mulai.isBefore(p.mulai) ? p.mulai : b.mulai;
        final e = b.selesai.isAfter(p.selesai) ? p.selesai : b.selesai;
        out.add((DateFormat('MMM', 'id_ID').format(d), Periode(s, e, JenisPeriode.kustom)));
        d = DateTime(d.year, d.month + 1, 1);
      }
    } else if (p.jenis == JenisPeriode.bulanan || hari > 14) {
      var s = p.mulai;
      var i = 1;
      while (!s.isAfter(p.selesai)) {
        var e = s.add(const Duration(days: 6));
        if (e.isAfter(p.selesai)) e = p.selesai;
        out.add(('Mg $i', Periode(s, e, JenisPeriode.kustom)));
        s = e.add(const Duration(days: 1));
        i++;
      }
    } else {
      for (var i = 0; i < hari; i++) {
        final d = p.mulai.add(Duration(days: i));
        out.add((DateFormat('E d', 'id_ID').format(d), Periode(d, d, JenisPeriode.kustom)));
      }
    }
    return out;
  }

  Future<void> _load() async {
    setState(() => loading = true);
    final t = await hitungLabaRugi(periode);
    final list = <_Bagian>[];
    for (final (label, p) in _pecah(periode)) {
      list.add(_Bagian(label, await hitungLabaRugi(p)));
    }
    if (!mounted) return;
    setState(() {
      total = t;
      bagian = list;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = total;
    return Scaffold(
      appBar: AppBar(title: const Text('Rekap Mingguan & Bulanan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PeriodeBar(
            periode: periode,
            onChanged: (p) {
              periode = p;
              _load();
            }),
        const SizedBox(height: 12),
        if (loading || t == null)
          const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
        else ...[
          Row(children: [
            Expanded(
                child: StatCard(
                    label: 'Pendapatan',
                    value: rupiah(t.totalPendapatan),
                    icon: Icons.south_west_rounded,
                    color: AppColors.income,
                    bg: AppColors.incomeLight)),
            const SizedBox(width: 10),
            Expanded(
                child: StatCard(
                    label: 'Biaya (HPP + beban)',
                    value: rupiah(t.totalBiaya),
                    icon: Icons.north_east_rounded,
                    color: AppColors.coral,
                    bg: AppColors.coralLight)),
          ]),
          const SizedBox(height: 10),
          Card(
            color: t.labaBersih >= 0 ? AppColors.income : AppColors.coral,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Icon(t.labaBersih >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    color: Colors.white, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(t.labaBersih >= 0 ? 'LABA BERSIH' : 'RUGI BERSIH',
                        style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(rupiah(t.labaBersih),
                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    ),
                    Text('Pendapatan - Biaya = selisih periode ${periode.label}',
                        style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                  ]),
                ),
              ]),
            ),
          ),
          const SectionTitle('Grafik Pendapatan vs Biaya'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
              child: Column(children: [
                SizedBox(height: 200, child: _Grafik(bagian: bagian)),
                const SizedBox(height: 8),
                const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Legend(AppColors.income, 'Pendapatan'),
                  SizedBox(width: 16),
                  _Legend(AppColors.coral, 'Biaya'),
                ]),
              ]),
            ),
          ),
          const SectionTitle('Rincian'),
          Card(
            child: Column(children: [
              const ListTile(
                dense: true,
                title: Row(children: [
                  Expanded(flex: 2, child: Text('Periode', style: TextStyle(fontWeight: FontWeight.w800))),
                  Expanded(flex: 3, child: Text('Pendapatan', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w800))),
                  Expanded(flex: 3, child: Text('Biaya', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w800))),
                  Expanded(flex: 3, child: Text('Laba/Rugi', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w800))),
                ]),
              ),
              for (final b in bagian) ...[
                const Divider(height: 1),
                ListTile(
                  dense: true,
                  title: Row(children: [
                    Expanded(flex: 2, child: Text(b.label)),
                    Expanded(flex: 3, child: Text(angka(b.lr.totalPendapatan), textAlign: TextAlign.right)),
                    Expanded(flex: 3, child: Text(angka(b.lr.totalBiaya), textAlign: TextAlign.right)),
                    Expanded(
                        flex: 3,
                        child: Text(angka(b.lr.labaBersih),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: b.lr.labaBersih >= 0 ? AppColors.income : AppColors.coral))),
                  ]),
                ),
              ],
            ]),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => LaporanScreen(periodeAwal: periode))),
            icon: const Icon(Icons.description_rounded),
            label: const Text('Lihat & Unduh Laporan Lengkap'),
          ),
        ],
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color c;
  final String t;
  const _Legend(this.c, this.t);
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(t, style: const TextStyle(fontSize: 12)),
      ]);
}

class _Grafik extends StatelessWidget {
  final List<_Bagian> bagian;
  const _Grafik({required this.bagian});
  @override
  Widget build(BuildContext context) {
    final maxV = bagian.fold<double>(
        1, (a, b) => math.max(a, math.max(b.lr.totalPendapatan, b.lr.totalBiaya)));
    return LayoutBuilder(builder: (ctx, c) {
      final scroll = bagian.length > 8;
      final w = scroll ? bagian.length * 44.0 : c.maxWidth;
      final chart = SizedBox(
        width: w,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final b in bagian)
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Expanded(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.center, children: [
                    _bar(b.lr.totalPendapatan / maxV, AppColors.income),
                    const SizedBox(width: 3),
                    _bar(b.lr.totalBiaya / maxV, AppColors.coral),
                  ]),
                ),
                const SizedBox(height: 6),
                Text(b.label, style: const TextStyle(fontSize: 10.5), maxLines: 1, overflow: TextOverflow.clip),
              ]),
            ),
        ]),
      );
      return scroll ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: chart) : chart;
    });
  }

  Widget _bar(double frac, Color color) => LayoutBuilder(
        builder: (ctx, c) => Container(
          width: 12,
          height: math.max(2, c.maxHeight * frac.clamp(0.0, 1.0)),
          decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
        ),
      );
}
