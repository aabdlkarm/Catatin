import 'package:catatin_app/core/format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  test('formatDue memakai pola id_ID', () {
    expect(formatDue(DateTime(2026, 11, 24, 13, 0)), 'Sel, 24 Nov 13:00');
  });

  test('formatMinute', () {
    expect(formatMinute(0), '00:00');
    expect(formatMinute(13 * 60 + 5), '13:05');
    expect(formatMinute(1439), '23:59');
  });

  test('formatEdited', () async {
    await initializeDateFormatting('id_ID');
    final now = DateTime(2026, 11, 23, 10, 0);
    expect(formatEdited(DateTime(2026, 11, 23, 9, 59, 40), now), 'Baru saja');
    expect(formatEdited(DateTime(2026, 11, 23, 10, 5), now), 'Baru saja'); // jam mundur
    expect(formatEdited(DateTime(2026, 11, 23, 9, 15), now), 'Diubah 45 menit lalu');
    expect(formatEdited(DateTime(2026, 11, 23, 7, 0), now), 'Diubah 3 jam lalu');
    expect(formatEdited(DateTime(2026, 11, 23, 0, 30), now), 'Diubah 9 jam lalu');
    expect(formatEdited(DateTime(2026, 11, 22, 23, 0), now), 'Kemarin');
    expect(formatEdited(DateTime(2026, 11, 21, 8, 0), now), 'Sab, 21 Nov');
    // Lewat tengah malam, < 60 menit.
    expect(formatEdited(DateTime(2026, 11, 22, 23, 50), DateTime(2026, 11, 23, 0, 10)), 'Diubah 20 menit lalu');
    // 70 menit, beda tanggal.
    expect(formatEdited(DateTime(2026, 11, 22, 23, 0), DateTime(2026, 11, 23, 0, 10)), 'Kemarin');
    // Batas tepat 1 menit dan 60 menit.
    expect(formatEdited(DateTime(2026, 11, 23, 9, 59), now), 'Diubah 1 menit lalu');
    expect(formatEdited(DateTime(2026, 11, 23, 9, 0), now), 'Diubah 1 jam lalu');
    // Tahun lalu (1 Jan → 31 Des) tetap Kemarin.
    expect(formatEdited(DateTime(2025, 12, 31, 20), DateTime(2026, 1, 1, 9)), 'Kemarin');
  });
}
