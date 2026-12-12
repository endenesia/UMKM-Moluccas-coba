# UMKM Moluccas

Aplikasi **all in one** untuk UMKM di Maluku, dibangun dengan **Flutter** (satu kode untuk **Android** dan **iPhone/iOS**).

| Menu | Isi |
|---|---|
| **Pembukuan** | Pemasukan (penjualan tunai, pembayaran piutang), pengeluaran (bahan baku/stok, upah/gaji, biaya operasional), stok barang masuk/keluar, utang & piutang, rekap mingguan/bulanan, laporan. |
| **Laporan** | Laba Rugi, Operasional, Buku Kas Umum, Buku Utang, Buku Piutang, Buku Stok & Persediaan, Buku Kas Pemasukan, Buku Kas Pengeluaran — unduh **PDF / Word / Excel**. |
| **Legalitas** | NIB (oss.go.id), NPWP (Coretax DJP), Sertifikat BPOM (e-sertifikasi.pom.go.id), Sertifikat Halal (ptsp.halal.go.id). |
| **Pembiayaan** | KUR (syarat, penyalur BRI, Mandiri, BNI, BTN, Bank Maluku-Malut, Pegadaian) & UMi (syarat, penyalur Pegadaian & PNM) + simulasi angsuran. |

## Database
SQLite **lokal di HP** (`umkm_moluccas.db`) — tanpa server, tanpa database eksternal, bisa dipakai offline.
Cadangkan/pulihkan dari menu **Pengaturan**.

## Build cepat
```bash
# butuh Flutter 3.32+ (stable) dan Android Studio / Xcode
./setup.sh            # Windows: setup.bat
flutter build apk --release        # hasil: build/app/outputs/flutter-apk/app-release.apk
flutter build ipa                  # iOS, di Mac dengan akun Apple Developer
```

Tanpa memasang Flutter: unggah folder ini ke GitHub, workflow `.github/workflows/build.yml`
akan otomatis membuat APK (tab **Actions → Artifacts**).

Panduan lengkap ada di dokumen **Tutorial UMKM Moluccas.docx**.

## Struktur
```
lib/
  main.dart                 - titik masuk aplikasi
  theme.dart                - palet warna (#F5EBDD, #F2765E, #315B8C, #413333)
  db/database.dart          - skema & logika database lokal
  reports/laporan.dart      - perhitungan laba rugi & penyusunan 8 laporan
  reports/export_*.dart     - pembuat file PDF, Word (.docx), Excel (.xlsx)
  screens/                  - seluruh halaman aplikasi
  widgets/common.dart       - komponen tampilan bersama
tool/setup.dart             - penyesuaian AndroidManifest & Info.plist
```
