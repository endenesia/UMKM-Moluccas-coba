@echo off
REM Menyiapkan & membangun UMKM Moluccas (Windows)
call flutter create --org id.umkmmoluccas --project-name umkm_moluccas --platforms android,ios .
call dart tool\setup.dart
call flutter pub get
call dart run flutter_launcher_icons
echo.
echo Siap! Build APK:  flutter build apk --release
pause
