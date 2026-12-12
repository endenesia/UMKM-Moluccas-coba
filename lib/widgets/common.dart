import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../theme.dart';
import '../utils/format.dart';

class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const SectionTitle(this.text, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
        child: Row(children: [
          Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(color: AppColors.coral, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.brown))),
          if (trailing != null) trailing!,
        ]),
      );
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback? onTap;
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bg,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, size: 18, color: color),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(label,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.2)),
                ),
              ]),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
              ),
            ]),
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? sub;
  const EmptyState({super.key, required this.icon, required this.text, this.sub});
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.blueLight,
              child: Icon(icon, size: 34, color: AppColors.blue),
            ),
            const SizedBox(height: 14),
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            if (sub != null) ...[
              const SizedBox(height: 6),
              Text(sub!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            ],
          ]),
        ),
      );
}

/// Kartu menu berwarna (dipakai di beranda & hub)
class MenuCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;
  const MenuCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.color,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              Text(title,
                  maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, height: 1.2)),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11.5, color: Colors.black54, height: 1.25)),
              ],
            ]),
          ),
        ),
      );
}

/// Formatter ribuan: 1250000 -> 1.250.000
class RibuanFormatter extends TextInputFormatter {
  final _f = NumberFormat.decimalPattern('id_ID');
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue(text: '');
    final s = _f.format(int.parse(digits));
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class UangField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool wajib;
  final ValueChanged<String>? onChanged;
  const UangField({
    super.key,
    required this.controller,
    this.label = 'Jumlah (Rp)',
    this.helper,
    this.wajib = true,
    this.onChanged,
  });
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [RibuanFormatter()],
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixText: 'Rp ',
          helperText: helper,
          helperMaxLines: 3,
        ),
        validator: (v) {
          if (!wajib) return null;
          if (parseAngka(v ?? '') <= 0) return 'Isi jumlah lebih dari 0';
          return null;
        },
      );
}

class AngkaField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  const AngkaField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.onChanged,
    this.validator,
  });
  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        onChanged: onChanged,
        validator: validator,
        decoration: InputDecoration(labelText: label, suffixText: suffix),
      );
}

class TanggalField extends StatelessWidget {
  final DateTime value;
  final String label;
  final ValueChanged<DateTime> onChanged;
  final bool bolehKosong;
  final VoidCallback? onClear;
  final bool kosong;
  const TanggalField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Tanggal',
    this.bolehKosong = false,
    this.onClear,
    this.kosong = false,
  });
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final d = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2015),
            lastDate: DateTime(2100),
            locale: const Locale('id', 'ID'),
          );
          if (d != null) onChanged(d);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: bolehKosong && !kosong
                ? IconButton(icon: const Icon(Icons.clear), onPressed: onClear)
                : const Icon(Icons.calendar_month_rounded, color: AppColors.blue),
          ),
          child: Text(kosong ? 'Tidak ada' : tglPanjang(value)),
        ),
      );
}

/// Pemilih periode laporan: Mingguan / Bulanan / Tahunan / Kustom
class PeriodeBar extends StatelessWidget {
  final Periode periode;
  final ValueChanged<Periode> onChanged;
  final bool tampilkanTahunan;
  const PeriodeBar({super.key, required this.periode, required this.onChanged, this.tampilkanTahunan = true});

  @override
  Widget build(BuildContext context) {
    final items = <JenisPeriode, String>{
      JenisPeriode.mingguan: 'Mingguan',
      JenisPeriode.bulanan: 'Bulanan',
      if (tampilkanTahunan) JenisPeriode.tahunan: 'Tahunan',
      JenisPeriode.kustom: 'Pilih',
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(children: [
          SegmentedButton<JenisPeriode>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              selectedBackgroundColor: AppColors.blue,
              selectedForegroundColor: Colors.white,
              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              visualDensity: VisualDensity.compact,
            ),
            segments: [
              for (final e in items.entries) ButtonSegment(value: e.key, label: Text(e.value)),
            ],
            selected: {periode.jenis},
            onSelectionChanged: (s) async {
              final j = s.first;
              final now = DateTime.now();
              switch (j) {
                case JenisPeriode.mingguan:
                  onChanged(Periode.minggu(now));
                  break;
                case JenisPeriode.bulanan:
                  onChanged(Periode.bulan(now));
                  break;
                case JenisPeriode.tahunan:
                  onChanged(Periode.tahun(now.year));
                  break;
                case JenisPeriode.kustom:
                  final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(2015),
                    lastDate: DateTime(2100),
                    initialDateRange: DateTimeRange(start: periode.mulai, end: periode.selesai),
                    locale: const Locale('id', 'ID'),
                  );
                  if (r != null) onChanged(Periode(r.start, r.end, JenisPeriode.kustom));
                  break;
              }
            },
          ),
          const SizedBox(height: 6),
          Row(children: [
            IconButton(
              onPressed: () => onChanged(periode.geser(-1)),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(periode.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            ),
            IconButton(
              onPressed: () => onChanged(periode.geser(1)),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ]),
        ]),
      ),
    );
  }
}

Future<bool> konfirmasi(BuildContext context, String judul, String pesan,
    {String ya = 'Hapus', Color warna = AppColors.coral}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: warna),
          onPressed: () => Navigator.pop(c, true),
          child: Text(ya),
        ),
      ],
    ),
  );
  return r ?? false;
}

void pesan(BuildContext context, String teks, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(teks),
    backgroundColor: error ? const Color(0xFFC0392B) : AppColors.brown,
    behavior: SnackBarBehavior.floating,
  ));
}

/// Label kecil berwarna
class Chip2 extends StatelessWidget {
  final String text;
  final Color color;
  final Color bg;
  const Chip2(this.text, {super.key, required this.color, required this.bg});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
      );
}

/// Dropdown bergaya input (kompatibel lintas versi Flutter)
class PilihanField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  const PilihanField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });
  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            hint: hint == null ? null : Text(hint!),
            items: items,
            onChanged: onChanged,
          ),
        ),
      );
}
