import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../theme.dart';

/// Menyimpan file ke memori HP.
/// Android: folder "Download/UMKM Moluccas" (bisa dilihat di aplikasi File Manager).
///          Jika tidak diizinkan sistem, disimpan di folder aplikasi.
/// iOS    : folder Documents aplikasi (terlihat di aplikasi "File" > Di iPhone Saya > UMKM Moluccas).
Future<File> simpanKeHP(String namaFile, Uint8List bytes, {String subfolder = 'Laporan'}) async {
  final stamp = DateFormat('HHmmss').format(DateTime.now());
  final ext = p.extension(namaFile);
  final base = p.basenameWithoutExtension(namaFile);
  final finalName = '${base}_$stamp$ext';

  if (Platform.isAndroid) {
    try {
      final dir = Directory('/storage/emulated/0/Download/UMKM Moluccas/$subfolder');
      await dir.create(recursive: true);
      final f = File(p.join(dir.path, finalName));
      await f.writeAsBytes(bytes, flush: true);
      return f;
    } catch (_) {
      // lanjut ke folder aplikasi
    }
    final ext0 = await getExternalStorageDirectory();
    final dir = Directory(p.join((ext0 ?? await getApplicationDocumentsDirectory()).path, subfolder));
    await dir.create(recursive: true);
    final f = File(p.join(dir.path, finalName));
    await f.writeAsBytes(bytes, flush: true);
    return f;
  }
  final docs = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(docs.path, subfolder));
  await dir.create(recursive: true);
  final f = File(p.join(dir.path, finalName));
  await f.writeAsBytes(bytes, flush: true);
  return f;
}

Future<void> bukaFile(BuildContext context, String path) async {
  final r = await OpenFilex.open(path);
  if (r.type != ResultType.done && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Tidak ada aplikasi untuk membuka file ini (${r.message}). '
          'Pasang aplikasi PDF/Word/Excel, atau gunakan tombol Bagikan.'),
    ));
  }
}

Future<void> bagikanFile(String path, {String? teks}) async {
  await SharePlus.instance.share(ShareParams(files: [XFile(path)], text: teks));
}

/// Lembar bawah setelah file berhasil diunduh
Future<void> tampilkanFileTersimpan(BuildContext context, File f, {String judul = 'File berhasil diunduh'}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const CircleAvatar(
                backgroundColor: AppColors.incomeLight,
                child: Icon(Icons.download_done_rounded, color: AppColors.income),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(judul,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 12),
            Text(p.basename(f.path), style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Lokasi: ${f.parent.path}',
                style: const TextStyle(fontSize: 12, color: Colors.black54)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    bukaFile(context, f.path);
                  },
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Buka'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    bagikanFile(f.path);
                  },
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Bagikan / Simpan'),
                ),
              ),
            ]),
          ],
        ),
      ),
    ),
  );
}
