import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:umkm_moluccas/utils/format.dart';

void main() {
  setUpAll(() async => initializeDateFormatting('id_ID'));

  test('parse angka format Indonesia', () {
    expect(parseAngka('1.250.000'), 1250000);
    expect(parseAngka('2,5'), 2.5);
    expect(parseAngka('2.5'), 2.5);
    expect(parseAngka(''), 0);
  });

  test('periode bulanan & mingguan', () {
    final b = Periode.bulan(DateTime(2026, 2, 10));
    expect(b.dari, '2026-02-01');
    expect(b.sampai, '2026-02-28');
    final m = Periode.minggu(DateTime(2026, 12, 11)); // Jumat
    expect(m.dari, '2026-12-07'); // Senin
    expect(m.sampai, '2026-12-13');
  });
}
