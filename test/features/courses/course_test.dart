import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Course.fromJson', () {
    final c = Course.fromJson({
      'id': 'c1',
      'name': 'Kalkulus',
      'lecturer': null,
      'room': 'A1',
      'day_of_week': 1,
      'start_minute': 480,
      'end_minute': 580,
      'color': -16776961,
    });
    expect(c.startMinute, 480);
    expect(c.endMinute, 580);
    expect(c.room, 'A1');
    expect(c.lecturer, isNull);
    expect(c.color, 0xFF0000FF); // int32 dari Postgres dinormalisasi ke ARGB unsigned
  });

  test('CourseDraft.toJson trim dan kosong jadi null', () {
    expect(
      const CourseDraft(
        name: '  Kalkulus ',
        lecturer: '  ',
        room: null,
        dayOfWeek: 1,
        startMinute: 480,
        endMinute: 580,
        color: 0,
      ).toJson(),
      {
        'name': 'Kalkulus',
        'lecturer': null,
        'room': null,
        'day_of_week': 1,
        'start_minute': 480,
        'end_minute': 580,
        'color': 0,
      },
    );
  });

  test('dayNames', () {
    expect(dayNames, ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu']);
  });

  test('palet matkul baru dan foregroundOn', () {
    expect(courseColors, const [
      0xFF6C52E7,
      0xFF2D6DD1,
      0xFFD43D3B,
      0xFFCF23B3,
      0xFFF0A92B,
      0xFF188459,
      0xFF108091,
      0xFFD43F0F,
    ]);
    expect(foregroundOn(0xFF6C52E7), 0xFFFFFFFF);
    expect(foregroundOn(0xFFF0A92B), 0xFF1C1A33); // kuning → teks gelap
    expect(foregroundOn(0xFFFF9800), 0xFF1C1A33); // oranye palet v1
    expect(foregroundOn(0xFF3F51B5), 0xFFFFFFFF); // indigo palet v1
    for (final c in courseColors.where((c) => c != 0xFFF0A92B)) {
      expect(foregroundOn(c), 0xFFFFFFFF, reason: c.toRadixString(16));
    }
  });
}
