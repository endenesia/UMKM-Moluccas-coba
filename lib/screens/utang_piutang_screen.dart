import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../db/database.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

/// Buku Piutang (tabel = 'piutang') dan Buku Utang (tabel = 'utang')
class UtangPiutangScreen extends StatefulWidget {
  final String tabel;
  const UtangPiutangScreen({super.key, required this.tabel});
  @override
  State<UtangPiutangScreen> createState() => _UtangPiutangScreenState();
}

class _UtangPiutangScreenState extends State<UtangPiutangScreen> with SingleTickerProviderStateMixin {
  late final tab = TabController(length: 3, vsync: this);
  List<Map<String, Object?>> data = [];
  double totalSisa = 0;
  bool get isP => widget.tabel == 'piutang';

  @override
  void initState() {
    super.initState();
    tab.addListener(() {
      if (!tab.indexIsChanging) _load();
    });
    _load();
  }

  Future<void> _load() async {
    final status = tab.index == 0 ? 'belum' : (tab.index == 1 ? 'lunas' : null);
    final d = await AppDb.daftarUtangPiutang(widget.tabel, status: status);
    final s = await AppDb.sisaUtangPiutang(widget.tabel);
    if (mounted) {
      setState(() {
        data = d;
        totalSisa = s;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = isP ? AppColors.blue : AppColors.brown;
    return Scaffold(
      appBar: AppBar(
        title: Text(isP ? 'Buku Piutang' : 'Buku Utang'),
        backgroundColor: warna,
        bottom: TabBar(controller: tab, tabs: const [
          Tab(text: 'Belum Lunas'),
          Tab(text: 'Lunas'),
          Tab(text: 'Semua'),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
              context, MaterialPageRoute(builder: (_) => UtangPiutangForm(tabel: widget.tabel)));
          _load();
        },
        icon: const Icon(Icons.add),
        label: Text(isP ? 'Piutang Baru' : 'Utang Baru'),
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 100), children: [
        StatCard(
          label: isP ? 'Total piutang belum tertagih (uang di pelanggan)' : 'Total utang belum dibayar',
          value: rupiah(totalSisa),
          icon: isP ? Icons.request_quote_rounded : Icons.receipt_long_rounded,
          color: warna,
          bg: isP ? AppColors.blueLight : AppColors.creamDark,
        ),
        const SizedBox(height: 8),
        Text(
          isP
              ? 'Piutang = tagihan pelanggan yang membeli secara kredit (bon). Pelunasan otomatis masuk ke Buku Kas Pemasukan.'
              : 'Utang = kewajiban ke supplier (beli bahan/barang secara kredit) atau pinjaman modal. Pembayaran otomatis masuk ke Buku Kas Pengeluaran.',
          style: const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        const SizedBox(height: 10),
        if (data.isEmpty)
          EmptyState(
            icon: isP ? Icons.request_quote_outlined : Icons.receipt_long_outlined,
            text: isP ? 'Tidak ada piutang' : 'Tidak ada utang',
          )
        else
          for (final d in data) ...[
            _ItemCard(
              d: d,
              isP: isP,
              onTap: () async {
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => UtangPiutangDetail(tabel: widget.tabel, id: d['id'] as int)));
                _load();
              },
            ),
            const SizedBox(height: 8),
          ],
      ]),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final Map<String, Object?> d;
  final bool isP;
  final VoidCallback onTap;
  const _ItemCard({required this.d, required this.isP, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final jumlah = toD(d['jumlah']);
    final sisa = toD(d['sisa']);
    final lunas = sisa == 0;
    final jt = d['jatuh_tempo'] as String?;
    final telat = !lunas && jt != null && jt.isNotEmpty && jt.compareTo(dbDate(DateTime.now())) < 0;
    final progress = jumlah == 0 ? 0.0 : ((jumlah - sisa) / jumlah).clamp(0.0, 1.0);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(d['nama'] as String, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
              ),
              if (lunas)
                const Chip2('Lunas', color: AppColors.income, bg: AppColors.incomeLight)
              else if (telat)
                const Chip2('Jatuh tempo', color: AppColors.coral, bg: AppColors.coralLight)
              else
                const Chip2('Belum lunas', color: AppColors.blue, bg: AppColors.blueLight),
            ]),
            const SizedBox(height: 4),
            Text(
              [
                tgl(d['tanggal'] as String),
                if (!isP) d['jenis'] as String? ?? '',
                if ((d['keterangan'] as String?)?.isNotEmpty == true) d['keterangan'] as String,
              ].where((e) => e.isNotEmpty).join('  •  '),
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppColors.creamDark,
                color: lunas ? AppColors.income : AppColors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Text('Total ${rupiah(jumlah)}', style: const TextStyle(fontSize: 12.5))),
              Text('Sisa ${rupiah(sisa)}',
                  style: TextStyle(fontWeight: FontWeight.w800, color: lunas ? AppColors.income : AppColors.coral)),
            ]),
            if (jt != null && jt.isNotEmpty && !lunas)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Jatuh tempo: ${tgl(jt)}',
                    style: TextStyle(fontSize: 12, color: telat ? AppColors.coral : Colors.black54)),
              ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class UtangPiutangForm extends StatefulWidget {
  final String tabel;
  const UtangPiutangForm({super.key, required this.tabel});
  @override
  State<UtangPiutangForm> createState() => _UtangPiutangFormState();
}

class _UtangPiutangFormState extends State<UtangPiutangForm> {
  final form = GlobalKey<FormState>();
  final nama = TextEditingController();
  final telp = TextEditingController();
  final ket = TextEditingController();
  final jumlah = TextEditingController();
  final qty = TextEditingController();
  DateTime tanggal = DateTime.now();
  DateTime? jatuhTempo;
  late String jenis = isP ? 'Penjualan Kredit' : JenisUtang.pembelian;
  int? barangId;
  List<Map<String, Object?>> barang = [];
  bool get isP => widget.tabel == 'piutang';
  bool get pakaiBarang => isP || jenis == JenisUtang.pembelian;

  @override
  void initState() {
    super.initState();
    AppDb.daftarBarang().then((b) {
      if (mounted) setState(() => barang = b);
    });
  }

  void _hitung() {
    final b = barang.where((e) => e['id'] == barangId).firstOrNull;
    final q = parseAngka(qty.text);
    if (b == null || q <= 0) return;
    final h = isP ? toD(b['harga_jual']) : toD(b['harga_beli']);
    if (h <= 0) return;
    jumlah.text = RibuanFormatter()
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: '${(h * q).round()}'))
        .text;
  }

  @override
  Widget build(BuildContext context) {
    final satuan = barang.where((e) => e['id'] == barangId).firstOrNull?['satuan'] as String?;
    return Scaffold(
      appBar: AppBar(title: Text(isP ? 'Piutang Baru (Penjualan Kredit)' : 'Utang Baru')),
      body: Form(
        key: form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (!isP) ...[
            const Text('Jenis utang', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final j in JenisUtang.semua)
                ChoiceChip(
                  label: Text(j),
                  selected: jenis == j,
                  showCheckmark: false,
                  selectedColor: AppColors.brown,
                  labelStyle: TextStyle(color: jenis == j ? Colors.white : AppColors.brown, fontWeight: FontWeight.w600),
                  onSelected: (_) => setState(() {
                    jenis = j;
                    barangId = null;
                  }),
                ),
            ]),
            const SizedBox(height: 6),
            Text(
              jenis == JenisUtang.pembelian
                  ? 'Beli bahan/barang dari supplier dan belum dibayar. Stok bertambah & masuk HPP.'
                  : jenis == JenisUtang.biaya
                      ? 'Biaya usaha yang belum dibayar (mis. sewa, jasa). Dicatat sebagai beban di Laba Rugi.'
                      : 'Pinjaman modal (bank/koperasi/keluarga). Uang pinjaman otomatis masuk Buku Kas sebagai "Penerimaan Pinjaman".',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 14),
          ],
          TextFormField(
            controller: nama,
            decoration: InputDecoration(labelText: isP ? 'Nama pelanggan *' : 'Nama supplier / pemberi pinjaman *'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: telp,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'No. HP / WhatsApp (opsional)'),
          ),
          const SizedBox(height: 12),
          TanggalField(value: tanggal, onChanged: (d) => setState(() => tanggal = d)),
          const SizedBox(height: 12),
          TanggalField(
            label: 'Jatuh tempo (opsional)',
            value: jatuhTempo ?? tanggal.add(const Duration(days: 30)),
            kosong: jatuhTempo == null,
            bolehKosong: true,
            onClear: () => setState(() => jatuhTempo = null),
            onChanged: (d) => setState(() => jatuhTempo = d),
          ),
          const SizedBox(height: 12),
          if (pakaiBarang) ...[
            PilihanField<int?>(
              label: 'Barang (opsional - hubungkan ke Buku Stok)',
              value: barangId,
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('- Tidak dihubungkan ke stok -')),
                for (final b in barang)
                  DropdownMenuItem<int?>(
                      value: b['id'] as int,
                      child: Text('${b['nama']} (stok ${angka(toD(b['stok']))})', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) {
                setState(() => barangId = v);
                _hitung();
              },
            ),
            if (barangId != null) ...[
              const SizedBox(height: 12),
              AngkaField(
                controller: qty,
                label: 'Jumlah barang',
                suffix: satuan,
                onChanged: (_) => _hitung(),
                validator: (v) => parseAngka(v ?? '') <= 0 ? 'Isi jumlah barang' : null,
              ),
            ],
            const SizedBox(height: 12),
          ],
          UangField(controller: jumlah, label: isP ? 'Jumlah tagihan (Rp)' : 'Jumlah utang (Rp)'),
          const SizedBox(height: 12),
          TextFormField(controller: ket, decoration: const InputDecoration(labelText: 'Keterangan')),
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.save_rounded),
            label: const Text('Simpan'),
            onPressed: () async {
              if (!form.currentState!.validate()) return;
              await AppDb.tambahUtangPiutang(
                widget.tabel,
                nama: nama.text.trim(),
                telepon: telp.text.trim(),
                tanggal: dbDate(tanggal),
                jatuhTempo: jatuhTempo == null ? null : dbDate(jatuhTempo!),
                jenis: jenis,
                keterangan: ket.text.trim(),
                jumlah: parseAngka(jumlah.text),
                barangId: pakaiBarang ? barangId : null,
                qty: pakaiBarang && barangId != null ? parseAngka(qty.text) : null,
              );
              if (context.mounted) Navigator.pop(context, true);
            },
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class UtangPiutangDetail extends StatefulWidget {
  final String tabel;
  final int id;
  const UtangPiutangDetail({super.key, required this.tabel, required this.id});
  @override
  State<UtangPiutangDetail> createState() => _UtangPiutangDetailState();
}

class _UtangPiutangDetailState extends State<UtangPiutangDetail> {
  Map<String, Object?>? d;
  List<Map<String, Object?>> bayar = [];
  bool get isP => widget.tabel == 'piutang';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await AppDb.daftarUtangPiutang(widget.tabel);
    final x = all.where((e) => e['id'] == widget.id).firstOrNull;
    final b = await AppDb.pembayaran(widget.tabel, widget.id);
    if (mounted) {
      setState(() {
        d = x;
        bayar = b;
      });
    }
  }

  Future<void> _wa() async {
    var no = ((d!['telepon'] as String?) ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    if (no.startsWith('0')) no = '62${no.substring(1)}';
    final teks = isP
        ? 'Halo ${d!['nama']}, kami mengingatkan tagihan sebesar ${rupiah(toD(d!['sisa']))}'
            '${(d!['jatuh_tempo'] as String?)?.isNotEmpty == true ? ' yang jatuh tempo ${tgl(d!['jatuh_tempo'] as String)}' : ''}. Terima kasih.'
        : 'Halo ${d!['nama']}, ';
    final uri = Uri.parse('https://wa.me/$no?text=${Uri.encodeComponent(teks)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (d == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final sisa = toD(d!['sisa']);
    final telp = (d!['telepon'] as String?) ?? '';
    return Scaffold(
      appBar: AppBar(title: Text(isP ? 'Detail Piutang' : 'Detail Utang'), actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () async {
            final ok = await konfirmasi(context, 'Hapus data ini?',
                'Semua pembayaran, mutasi stok${!isP ? ' dan penerimaan pinjaman' : ''} yang terhubung juga akan dihapus.');
            if (!ok) return;
            await AppDb.hapusUtangPiutang(widget.tabel, widget.id);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d!['nama'] as String, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
              if (telp.isNotEmpty) Text(telp, style: const TextStyle(color: Colors.black54)),
              const Divider(height: 24),
              _kv('Tanggal', tgl(d!['tanggal'] as String)),
              _kv('Jenis', (d!['jenis'] as String?) ?? '-'),
              if (d!['barang_nama'] != null)
                _kv('Barang', '${d!['barang_nama']} ${angka(toD(d!['qty']))} ${d!['barang_satuan'] ?? ''}'),
              _kv('Keterangan', (d!['keterangan'] as String?)?.isNotEmpty == true ? d!['keterangan'] as String : '-'),
              _kv('Jatuh tempo',
                  (d!['jatuh_tempo'] as String?)?.isNotEmpty == true ? tgl(d!['jatuh_tempo'] as String) : '-'),
              _kv('Jumlah', rupiah(toD(d!['jumlah']))),
              _kv('Sudah dibayar', rupiah(toD(d!['dibayar']))),
              const SizedBox(height: 6),
              Text('Sisa ${rupiah(sisa)}',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900, color: sisa == 0 ? AppColors.income : AppColors.coral)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        if (sisa > 0)
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: isP ? AppColors.income : AppColors.coral),
            onPressed: _formBayar,
            icon: const Icon(Icons.payments_rounded),
            label: Text(isP ? 'Terima Pembayaran' : 'Bayar Utang'),
          ),
        if (telp.isNotEmpty && isP && sisa > 0) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _wa,
            icon: const Icon(Icons.chat_rounded),
            label: const Text('Ingatkan via WhatsApp'),
          ),
        ],
        const SectionTitle('Riwayat Pembayaran'),
        if (bayar.isEmpty)
          const Text('Belum ada pembayaran.')
        else
          Card(
            child: Column(children: [
              for (var i = 0; i < bayar.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.check_circle_rounded, color: AppColors.income),
                  title: Text(rupiah(toD(bayar[i]['jumlah'])), style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${tgl(bayar[i]['tanggal'] as String)}  •  ${bayar[i]['keterangan'] ?? ''}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () async {
                      if (await konfirmasi(context, 'Batalkan pembayaran?',
                          'Transaksi kas pembayaran ini akan dihapus.')) {
                        await AppDb.hapusTransaksi(bayar[i]['id'] as int);
                        _load();
                      }
                    },
                  ),
                ),
              ]
            ]),
          ),
      ]),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(k, style: const TextStyle(color: Colors.black54))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );

  Future<void> _formBayar() async {
    final sisa = toD(d!['sisa']);
    final jumlah = TextEditingController(
        text: RibuanFormatter()
            .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: '${sisa.round()}'))
            .text);
    final ket = TextEditingController();
    DateTime tanggal = DateTime.now();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(isP ? 'Terima Pembayaran' : 'Bayar Utang'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TanggalField(value: tanggal, onChanged: (x) => setS(() => tanggal = x)),
              const SizedBox(height: 10),
              UangField(controller: jumlah, helper: 'Sisa ${rupiah(sisa)}. Boleh dicicil.'),
              const SizedBox(height: 10),
              TextField(controller: ket, decoration: const InputDecoration(labelText: 'Keterangan (opsional)')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final j = parseAngka(jumlah.text);
    if (j <= 0) return;
    if (j > sisa + 0.5) {
      if (mounted) pesan(context, 'Jumlah melebihi sisa ${rupiah(sisa)}', error: true);
      return;
    }
    await AppDb.bayar(widget.tabel, d!, tanggal: dbDate(tanggal), jumlah: j, keterangan: ket.text.trim());
    _load();
  }
}
