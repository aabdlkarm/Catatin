import 'package:catatin_app/core/ui/theme/catatin_colors.dart';
import 'package:catatin_app/features/calendar/domain/calendar_entries.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_task_repository.dart';

Course course(String id, int day, int start) =>
    Course(id: id, name: id, dayOfWeek: day, startMinute: start, endMinute: start + 60, color: 0);

Course coloredCourse(String id, {required int day, required int start, required int color}) =>
    Course(id: id, name: id, dayOfWeek: day, startMinute: start, endMinute: start + 60, color: color);

String idOf(CalendarEntry e) => switch (e) {
  CourseEntry(:final course) => course.id,
  TaskEntry(:final task) => task.id,
};

void main() {
  final courses = [course('c10', 1, 600), course('c08', 1, 480), course('cSel', 2, 480)];
  final tasks = [
    task('t2330', due: DateTime(2026, 11, 23, 23, 30)),
    task('t0800', due: DateTime(2026, 11, 23, 8, 0)),
    task('t24', due: DateTime(2026, 11, 24, 0, 0)),
    task('tNoDate'),
    task('tDone', due: DateTime(2026, 11, 23, 12, 0), done: true),
  ];

  test('course hari itu urut jam, lalu tugas urut deadline (termasuk selesai)', () {
    final e = entriesForDay(DateTime(2026, 11, 23), courses, tasks);
    expect(e.map(idOf), ['c08', 'c10', 't0800', 'tDone', 't2330']);
  });

  test('hari tanpa jadwal kosong', () {
    expect(entriesForDay(DateTime(2026, 11, 29), courses, tasks), isEmpty);
  });

  test('jam pada parameter day diabaikan', () {
    expect(entriesForDay(DateTime(2026, 11, 24, 15), courses, tasks).map(idOf), ['cSel', 't24']);
  });

  test('monthGridDays: 42 hari mulai Senin', () {
    final days = monthGridDays(DateTime(2026, 11, 15));
    expect(days.length, 42);
    expect(days.first, DateTime(2026, 10, 26));
    expect(days.first.weekday, DateTime.monday);
    expect(days[6], DateTime(2026, 11, 1));
    expect(days.last, DateTime(2026, 12, 6));
  });

  test('monthGridDays aman di pergantian DST/bulan (Maret)', () {
    final days = monthGridDays(DateTime(2026, 3, 1));
    expect(days.toSet().length, 42);
    expect(days.every((d) => d.hour == 0), isTrue);
  });

  test('weekDays: Senin–Minggu minggu tersebut', () {
    final w = weekDays(DateTime(2026, 11, 25));
    expect(w.first, DateTime(2026, 11, 23));
    expect(w.last, DateTime(2026, 11, 29));
  });

  test('dayMarkers: matkul urut jam lalu tugas, maks 3', () {
    final mon = DateTime(2026, 11, 23); // Senin
    final a = coloredCourse('a', day: 1, start: 600, color: 0xFF2D6DD1);
    final b = coloredCourse('b', day: 1, start: 480, color: 0xFF6C52E7);
    final c = coloredCourse('c', day: 1, start: 700, color: 0xFF188459);
    final tk = task('t', due: DateTime(2026, 11, 23, 13));
    expect(dayMarkers(mon, [a, b], [tk]), [0xFF6C52E7, 0xFF2D6DD1, taskMarkerColor]);
    expect(dayMarkers(mon, [a, b, c], [tk]), [0xFF6C52E7, 0xFF2D6DD1, 0xFF188459]);
    expect(dayMarkers(DateTime(2026, 11, 29), [a, b], []), isEmpty);
  });

  test('dayMarkers: beberapa tugas tetap satu titik kuning', () {
    final ts = [task('x', due: DateTime(2026, 11, 24, 8)), task('y', due: DateTime(2026, 11, 24, 20))];
    expect(dayMarkers(DateTime(2026, 11, 24), [], ts), [taskMarkerColor]);
  });

  test('taskMarkerColor sama dengan token yellow', () {
    expect(taskMarkerColor, CatatinColors.light.yellow.toARGB32());
  });
}
