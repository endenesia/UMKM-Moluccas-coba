import 'package:flutter/material.dart';

import '../db/database.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Form input awal Pembukuan. Satu input bisa otomatis mengisi beberapa buku:
/// - Penjualan Tunai  (+barang) -> Buku Kas Pemasukan + Buku Stok (keluar)
/// - Bahan Baku/Stok  (+barang) -> Buku Kas Pengeluaran + Buku Stok (masuk)
/// - Pembayaran Piutang         -> Buku Kas Pemasukan + Buku Piutang (sisa berkurang)
/// - Pembayaran Utang           -> Buku Kas Pengeluaran + Buku Utang (sisa berkurang)
class TransaksiForm extends StatefulWidget {
  final String jenis; // MASUK / KELUAR
  const TransaksiForm({super.key, required this.jenis});
  @override
  State<TransaksiForm> createState() => _TransaksiFormState();
}

class _TransaksiFormState extends State<TransaksiForm> {
  final form = GlobalKey<FormState>();
  DateTime tanggal = DateTime.now();
  late String kategori;
  final jumlah = TextEditingController();
  final ket = TextEditingController();
  final qty = TextEditingController();
  int? barangId;
  int? refId;
  List<Map<String, Object?>> barang = [];
  List<Map<String, Object?>> tagihan = [];
  bool saving = false;

  bool get masuk => widget.jenis == 'MASUK';
  bool get pakaiBarang => kategori == Kategori.penjualanTunai || kategori == Kategori.bahanBaku;
  bool get pakaiRef => kategori == Kategori.pembayaranPiutang || kategori == Kategori.pembayaranUtang;
  String get tabelRef => kategori == Kategori.pembayaranPiutang ? 'piutang' : 'utang';

  @override
  void initState() {
    super.initState();
    kategori = masuk ? Kategori.pemasukan.first : Kategori.pengeluaran.first;
    _loadBarang();
  }

  Future<void> _loadBarang() async {
    final b = await AppDb.daftarBarang();
    if (mounted) setState(() => barang = b);
  }

  Future<void> _loadTagihan() async {
    final t = await AppDb.daftarUtangPiutang(tabelRef, status: 'belum');
    if (mounted) setState(() => tagihan = t);
  }

  Map<String, Object?>? get _barangTerpilih =>
      barang.where((b) => b['id'] == barangId).cast<Map<String, Object?>?>().firstOrNull;

  void _hitungOtomatis() {
    final b = _barangTerpilih;
    final q = parseAngka(qty.text);
    if (b == null || q <= 0) return;
    final harga = kategori == Kategori.penjualanTunai ? toD(b['harga_jual']) : toD(b['harga_beli']);
    if (harga <= 0) return;
    final v = (harga * q).round();
    jumlah.text = RibuanFormatter()
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: '$v'))
        .text;
  }

  Future<void> _simpan() async {
    if (!form.currentState!.validate()) return;
    final j = parseAngka(jumlah.text);
    if (pakaiRef) {
      final t = tagihan.where((e) => e['id'] == refId).firstOrNull;
      if (t == null) {
        pesan(context, 'Pilih ${tabelRef == 'piutang' ? 'piutang pelanggan' : 'utang'} yang dibayar', error: true);
        return;
      }
      if (j > toD(t['sisa']) + 0.5) {
        pesan(context, 'Jumlah melebihi sisa ${rupiah(toD(t['sisa']))}', error: true);
        return;
      }
    }
    if (pakaiBarang && barangId != null && kategori == Kategori.penjualanTunai) {
      final stok = toD(_barangTerpilih?['stok']);
      if (parseAngka(qty.text) > stok) {
        final lanjut = await konfirmasi(context, 'Stok tidak cukup',
            'Stok tersedia ${angka(stok)}. Tetap simpan? (stok akan menjadi minus)',
            ya: 'Tetap simpan', warna: AppColors.blue);
        if (!lanjut) return;
      }
    }
    setState(() => saving = true);
    if (pakaiRef) {
      final t = tagihan.firstWhere((e) => e['id'] == refId);
      await AppDb.bayar(tabelRef, t, tanggal: dbDate(tanggal), jumlah: j, keterangan: ket.text.trim());
    } else {
      await AppDb.tambahTransaksi(
        tanggal: dbDate(tanggal),
        jenis: widget.jenis,
        kategori: kategori,
        jumlah: j,
        keterangan: ket.text.trim(),
        barangId: pakaiBarang ? barangId : null,
        qty: pakaiBarang && barangId != null ? parseAngka(qty.text) : null,
      );
    }
    if (!mounted) return;
    pesan(context, 'Transaksi tersimpan');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final kategoriList = masuk ? Kategori.pemasukan : Kategori.pengeluaran;
    final warna = masuk ? AppColors.income : AppColors.coral;
    return Scaffold(
      appBar: AppBar(
        title: Text(masuk ? 'Catat Pemasukan' : 'Catat Pengeluaran'),
        backgroundColor: masuk ? AppColors.blue : AppColors.brown,
      ),
      body: Form(
        key: form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TanggalField(value: tanggal, onChanged: (d) => setState(() => tanggal = d)),
            const SizedBox(height: 14),
            const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final k in kategoriList)
                ChoiceChip(
                  label: Text(k),
                  selected: kategori == k,
                  selectedColor: warna,
                  labelStyle: TextStyle(
                      color: kategori == k ? Colors.white : AppColors.brown, fontWeight: FontWeight.w600),
                  showCheckmark: false,
                  onSelected: (_) {
                    setState(() {
                      kategori = k;
                      barangId = null;
                      refId = null;
                    });
                    if (pakaiRef) _loadTagihan();
                  },
                ),
            ]),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.blueLight, borderRadius: BorderRadius.circular(10)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.blue),
                const SizedBox(width: 8),
                Expanded(child: Text(Kategori.keterangan(kategori), style: const TextStyle(fontSize: 12.5))),
              ]),
            ),
            const SizedBox(height: 14),

            if (pakaiBarang) ...[
              PilihanField<int?>(
                value: barangId,
                label: 'Barang (opsional - hubungkan ke Buku Stok)',
                items: [
                  const DropdownMenuItem<int?>(value: null, child: Text('- Tidak dihubungkan ke stok -')),
                  for (final b in barang)
                    DropdownMenuItem<int?>(
                      value: b['id'] as int,
                      child: Text('${b['nama']}  (stok ${angka(toD(b['stok']))} ${b['satuan'] ?? ''})',
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) {
                  setState(() => barangId = v);
                  _hitungOtomatis();
                },
              ),
              if (barang.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 6, left: 4),
                  child: Text('Belum ada barang. Tambahkan di menu Stok & Persediaan.',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                ),
              if (barangId != null) ...[
                const SizedBox(height: 14),
                AngkaField(
                  controller: qty,
                  label: kategori == Kategori.penjualanTunai ? 'Jumlah terjual' : 'Jumlah dibeli',
                  suffix: _barangTerpilih?['satuan'] as String?,
                  onChanged: (_) => _hitungOtomatis(),
                  validator: (v) => parseAngka(v ?? '') <= 0 ? 'Isi jumlah barang' : null,
                ),
              ],
              const SizedBox(height: 14),
            ],

            if (pakaiRef) ...[
              PilihanField<int?>(
                value: refId,
                label: tabelRef == 'piutang' ? 'Pilih piutang pelanggan' : 'Pilih utang yang dibayar',
                hint: 'Pilih salah satu',
                items: [
                  for (final t in tagihan)
                    DropdownMenuItem<int?>(
                      value: t['id'] as int,
                      child: Text('${t['nama']} - sisa ${rupiah(toD(t['sisa']))}', overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) {
                  setState(() => refId = v);
                  final t = tagihan.where((e) => e['id'] == v).firstOrNull;
                  if (t != null) {
                    jumlah.text = RibuanFormatter()
                        .formatEditUpdate(TextEditingValue.empty,
                            TextEditingValue(text: '${toD(t['sisa']).round()}'))
                        .text;
                  }
                },
              ),
              if (tagihan.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 4),
                  child: Text(
                      'Tidak ada ${tabelRef == 'piutang' ? 'piutang' : 'utang'} yang belum lunas.',
                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ),
              const SizedBox(height: 14),
            ],

            UangField(
              controller: jumlah,
              helper: pakaiBarang && barangId != null
                  ? 'Terisi otomatis dari harga ${kategori == Kategori.penjualanTunai ? 'jual' : 'beli'} x jumlah. Boleh diubah.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: ket,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Keterangan (opsional)'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: warna),
              onPressed: saving ? null : _simpan,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
