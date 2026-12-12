import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../reports/export_docx.dart';
import '../reports/export_pdf.dart';
import '../reports/export_xlsx.dart';
import '../reports/laporan.dart';
import '../reports/report_data.dart';
import '../theme.dart';
import '../utils/files.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

enum FormatFile { pdf, word, excel }

/// Ekspor laporan ke PDF / Word / Excel lalu simpan ke HP
Future<void> unduhLaporan(BuildContext context, JenisLaporan j, Periode p, FormatFile f) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
  try {
    final data = await buatLaporan(j, p);
    late final List<int> bytes;
    late final String ext;
    switch (f) {
      case FormatFile.pdf:
        bytes = await buildPdf(data);
        ext = 'pdf';
        break;
      case FormatFile.word:
        bytes = buildDocx(data);
        ext = 'docx';
        break;
      case FormatFile.excel:
        bytes = buildXlsx(data);
        ext = 'xlsx';
        break;
    }
    final file = await simpanKeHP('${data.fileBase}.$ext', Uint8List.fromList(bytes));
    if (!context.mounted) return;
    Navigator.pop(context);
    await tampilkanFileTersimpan(context, file, judul: '${j.judul} (${ext.toUpperCase()}) berhasil diunduh');
  } catch (e) {
    if (!context.mounted) return;
    Navigator.pop(context);
    pesan(context, 'Gagal membuat file: $e', error: true);
  }
}

class LaporanScreen extends StatefulWidget {
  final Periode? periodeAwal;
  const LaporanScreen({super.key, this.periodeAwal});
  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  late Periode periode = widget.periodeAwal ?? Periode.bulan(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final utama = [
      JenisLaporan.labaRugi,
      JenisLaporan.operasional,
      JenisLaporan.kasUmum,
      JenisLaporan.utang,
      JenisLaporan.piutang,
      JenisLaporan.stok,
    ];
    final pembantu = [JenisLaporan.kasMasuk, JenisLaporan.kasKeluar];
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan & Unduh')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        PeriodeBar(periode: periode, onChanged: (p) => setState(() => periode = p)),
        const SizedBox(height: 10),
        const _AlurCard(),
        const SectionTitle('Laporan Hasil Akhir'),
        for (final j in utama) _LaporanCard(j: j, periode: periode),
        const SectionTitle('Buku Pembantu'),
        for (final j in pembantu) _LaporanCard(j: j, periode: periode),
        const SizedBox(height: 8),
        const Text(
          'File tersimpan di folder Download/UMKM Moluccas/Laporan (Android) atau '
          'aplikasi File > Di iPhone Saya > UMKM Moluccas (iPhone).',
          style: TextStyle(fontSize: 12, color: Colors.black54),
        ),
      ]),
    );
  }
}

class _AlurCard extends StatelessWidget {
  const _AlurCard();
  @override
  Widget build(BuildContext context) {
    Widget box(String t, Color c) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Text(t, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c)),
        );
    const arrow = Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.black38);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Alur pembukuan', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 4, runSpacing: 6, children: [
            box('Input transaksi', AppColors.blue),
            arrow,
            box('Buku Kas Masuk/Keluar', AppColors.income),
            box('Buku Stok', AppColors.income),
            box('Buku Utang/Piutang', AppColors.income),
            arrow,
            box('Rekap', AppColors.coral),
            arrow,
            box('Laba Rugi & Operasional', AppColors.brown),
          ]),
        ]),
      ),
    );
  }
}

class _LaporanCard extends StatelessWidget {
  final JenisLaporan j;
  final Periode periode;
  const _LaporanCard({required this.j, required this.periode});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            InkWell(
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => ReportPreview(j: j, periode: periode))),
              child: Row(children: [
                const Icon(Icons.description_rounded, color: AppColors.blue),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(j.judul, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    Text(j.deskripsi, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ]),
                ),
                const Icon(Icons.visibility_rounded, color: Colors.black38),
              ]),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _Btn('PDF', Icons.picture_as_pdf_rounded, const Color(0xFFC0392B),
                  () => unduhLaporan(context, j, periode, FormatFile.pdf))),
              const SizedBox(width: 8),
              Expanded(child: _Btn('Word', Icons.article_rounded, AppColors.blue,
                  () => unduhLaporan(context, j, periode, FormatFile.word))),
              const SizedBox(width: 8),
              Expanded(child: _Btn('Excel', Icons.grid_on_rounded, AppColors.income,
                  () => unduhLaporan(context, j, periode, FormatFile.excel))),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final String t;
  final IconData i;
  final Color c;
  final VoidCallback onTap;
  const _Btn(this.t, this.i, this.c, this.onTap);
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: c,
          side: BorderSide(color: c.withValues(alpha: 0.6)),
          padding: const EdgeInsets.symmetric(vertical: 10),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        onPressed: onTap,
        icon: Icon(i, size: 18),
        label: Text(t),
      );
}

// ---------------------------------------------------------------------------
/// Pratinjau laporan di dalam aplikasi
class ReportPreview extends StatelessWidget {
  final JenisLaporan j;
  final Periode periode;
  const ReportPreview({super.key, required this.j, required this.periode});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(j.judul), actions: [
        PopupMenuButton<FormatFile>(
          icon: const Icon(Icons.download_rounded),
          onSelected: (f) => unduhLaporan(context, j, periode, f),
          itemBuilder: (_) => const [
            PopupMenuItem(value: FormatFile.pdf, child: Text('Unduh PDF')),
            PopupMenuItem(value: FormatFile.word, child: Text('Unduh Word (.docx)')),
            PopupMenuItem(value: FormatFile.excel, child: Text('Unduh Excel (.xlsx)')),
          ],
        ),
      ]),
      body: FutureBuilder<ReportData>(
        future: buatLaporan(j, periode),
        builder: (ctx, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final r = snap.data!;
          final lebar = r.columns.fold<int>(0, (a, c) => a + c.flex) * 34.0;
          return ListView(padding: const EdgeInsets.all(12), children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  Text(r.namaUsaha.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.blue, fontSize: 16)),
                  Text(r.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(r.periode.labelLaporan, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 24),
                  child: SizedBox(
                    width: lebar < MediaQuery.of(context).size.width - 24 ? MediaQuery.of(context).size.width - 24 : lebar,
                    child: Column(children: [
                      _row(r, null, header: true),
                      for (final row in r.rows) _row(r, row),
                    ]),
                  ),
                ),
              ),
            ),
            if (r.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final n in r.notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $n', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ),
            ],
          ]);
        },
      ),
    );
  }

  Widget _row(ReportData r, ReportRow? row, {bool header = false}) {
    final style = row?.style ?? RowStyle.normal;
    Color? bg;
    if (header) bg = AppColors.blue;
    if (style == RowStyle.section) bg = AppColors.cream;
    if (style == RowStyle.total) bg = AppColors.blueLight;
    final bold = header || (style != RowStyle.normal && style != RowStyle.indent);
    return Container(
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(children: [
        for (var i = 0; i < r.columns.length; i++)
          Expanded(
            flex: r.columns[i].flex,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Text(
                header ? r.columns[i].title : ReportData.text(i < row!.cells.length ? row.cells[i] : null),
                textAlign: r.columns[i].numeric ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
                  color: header ? Colors.white : AppColors.brown,
                ),
              ),
            ),
          ),
      ]),
    );
  }
}
