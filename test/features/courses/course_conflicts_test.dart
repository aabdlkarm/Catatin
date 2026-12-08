import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/courses/domain/course_conflicts.dart';
import 'package:flutter_test/flutter_test.dart';

Course course(String id, int day, int start, int end) =>
    Course(id: id, name: 'MK $id', dayOfWeek: day, startMinute: start, endMinute: end, color: 0xFF6C52E7);

CourseDraft draft(int day, int start, int end) =>
    CourseDraft(name: 'Baru', dayOfWeek: day, startMinute: start, endMinute: end, color: 0xFF6C52E7);

void main() {
  final existing = [
    course('a', 1, 8 * 60, 9 * 60 + 40),
    course('b', 1, 13 * 60, 14 * 60),
    course('c', 2, 8 * 60, 10 * 60),
  ];

  test('jam beririsan di hari yang sama = bentrok', () {
    final r = findCourseConflicts(draft(1, 9 * 60, 11 * 60), existing);
    expect(r.map((c) => c.id), ['a']);
  });

  test('jam yang hanya bersambung bukan bentrok', () {
    expect(findCourseConflicts(draft(1, 9 * 60 + 40, 11 * 60), existing), isEmpty);
    expect(findCourseConflicts(draft(1, 7 * 60, 8 * 60), existing), isEmpty);
  });

  test('hari lain tidak bentrok', () {
    expect(findCourseConflicts(draft(3, 8 * 60, 10 * 60), existing), isEmpty);
  });

  test('beberapa bentrok diurutkan menurut jam mulai', () {
    final r = findCourseConflicts(draft(1, 8 * 60, 14 * 60), existing);
    expect(r.map((c) => c.id), ['a', 'b']);
  });

  test('draft yang membungkus matkul lain tetap bentrok', () {
    expect(findCourseConflicts(draft(1, 7 * 60, 15 * 60), existing).length, 2);
  });

  test('excludeId: matkul yang sedang diubah tidak bentrok dengan dirinya sendiri', () {
    expect(findCourseConflicts(draft(1, 8 * 60, 9 * 60), existing, excludeId: 'a'), isEmpty);
  });
}
