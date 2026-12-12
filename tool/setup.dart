// Skrip penyesuaian folder android/ & ios/ setelah "flutter create".
// Jalankan dari folder proyek:  dart tool/setup.dart
import 'dart:io';

void main() {
  _android();
  _ios();
  stdout.writeln('Selesai. Lanjutkan: flutter pub get && dart run flutter_launcher_icons');
}

void _android() {
  final f = File('android/app/src/main/AndroidManifest.xml');
  if (!f.existsSync()) {
    stderr.writeln('android/ belum ada. Jalankan dulu:\n'
        'flutter create --org id.umkmmoluccas --project-name umkm_moluccas --platforms android,ios .');
    exit(1);
  }
  var s = f.readAsStringSync();
  s = s.replaceFirst(RegExp(r'android:label="[^"]*"'), 'android:label="UMKM Moluccas"');
  const intent = '<intent>\n'
      '            <action android:name="android.intent.action.VIEW" />\n'
      '            <data android:scheme="https" />\n'
      '        </intent>';
  if (!s.contains('android:scheme="https"')) {
    if (s.contains('<queries>')) {
      s = s.replaceFirst('<queries>', '<queries>\n        $intent');
    } else {
      s = s.replaceFirst('</manifest>', '    <queries>\n        $intent\n    </queries>\n</manifest>');
    }
  }
  f.writeAsStringSync(s);
  stdout.writeln('✓ AndroidManifest.xml disesuaikan');
}

void _ios() {
  final f = File('ios/Runner/Info.plist');
  if (!f.existsSync()) {
    stdout.writeln('- ios/ tidak ditemukan, dilewati');
    return;
  }
  var s = f.readAsStringSync();
  s = s.replaceFirstMapped(
      RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*(</string>)'),
      (m) => '${m[1]}UMKM Moluccas${m[2]}');
  final tambahan = StringBuffer();
  if (!s.contains('UIFileSharingEnabled')) {
    tambahan.write('\t<key>UIFileSharingEnabled</key>\n\t<true/>\n');
  }
  if (!s.contains('LSSupportsOpeningDocumentsInPlace')) {
    tambahan.write('\t<key>LSSupportsOpeningDocumentsInPlace</key>\n\t<true/>\n');
  }
  if (!s.contains('LSApplicationQueriesSchemes')) {
    tambahan.write('\t<key>LSApplicationQueriesSchemes</key>\n\t<array>\n'
        '\t\t<string>https</string>\n\t\t<string>whatsapp</string>\n\t</array>\n');
  }
  if (tambahan.isNotEmpty) {
    final i = s.lastIndexOf('</dict>');
    s = s.substring(0, i) + tambahan.toString() + s.substring(i);
  }
  f.writeAsStringSync(s);
  stdout.writeln('✓ Info.plist disesuaikan');
}
