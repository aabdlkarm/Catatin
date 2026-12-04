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
      'absent_count': 2,
      'max_absences': 4,
    });
    expect(c.startMinute, 480);
    expect(c.endMinute, 580);
    expect(c.room, 'A1');
    expect(c.lecturer, isNull);
    expect(c.color, 0xFF0000FF); // int32 dari Postgres dinormalisasi ke ARGB unsigned
    expect(c.absentCount, 2);
    expect(c.maxAbsences, 4);
  });

  test('Course.fromJson default absensi saat field kosong', () {
    final c = Course.fromJson({
      'id': 'c1',
      'name': 'Kalkulus',
      'day_of_week': 1,
      'start_minute': 480,
      'end_minute': 580,
      'color': 0xFF6C52E7,
    });
    expect(c.absentCount, 0);
    expect(c.maxAbsences, isNull);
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
        'absent_count': 0,
        'max_absences': null,
      },
    );
  });

  test('CourseDraft.toJson menyimpan absentCount dan maxAbsences', () {
    expect(
      const CourseDraft(
        name: 'Algoritma',
        dayOfWeek: 3,
        startMinute: 600,
        endMinute: 700,
        color: 0xFF6C52E7,
        absentCount: 1,
        maxAbsences: 3,
      ).toJson(),
      {
        'name': 'Algoritma',
        'lecturer': null,
        'room': null,
        'day_of_week': 3,
        'start_minute': 600,
        'end_minute': 700,
        'color': 0xFF6C52E7.toSigned(32),
        'absent_count': 1,
        'max_absences': 3,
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