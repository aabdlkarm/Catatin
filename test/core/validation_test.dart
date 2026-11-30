import 'package:catatin_app/core/validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('requiredText menolak kosong dan hanya spasi', () {
    expect(requiredText('   ', max: 200), 'Wajib diisi');
    expect(requiredText(null, max: 200), 'Wajib diisi');
    expect(requiredText('', max: 200), 'Wajib diisi');
  });

  test('requiredText menolak lebih dari max setelah trim', () {
    expect(requiredText('a' * 201, max: 200), 'Maksimal 200 karakter');
    expect(requiredText('  ok  ', max: 2), isNull);
  });

  test('optionalText hanya cek panjang', () {
    expect(optionalText('', max: 10), isNull);
    expect(optionalText(null, max: 10), isNull);
    expect(optionalText('a' * 11, max: 10), 'Maksimal 10 karakter');
  });
}
