#!/usr/bin/env bash
# Menyiapkan & membangun UMKM Moluccas (macOS / Linux)
set -e
flutter create --org id.umkmmoluccas --project-name umkm_moluccas --platforms android,ios .
dart tool/setup.dart
flutter pub get
dart run flutter_launcher_icons
echo ""
echo "Siap! Build APK:  flutter build apk --release"
echo "Build iOS (Mac): flutter build ipa"
