import 'package:catatin_app/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Task.fromJson membaca due_at UTC sebagai lokal', () {
    final t = Task.fromJson({
      'id': 't1',
      'title': 'Laporan',
      'description': null,
      'course_id': null,
      'due_at': '2026-11-24T06:00:00Z',
      'is_done': false,
      'created_at': '2026-11-23T00:00:00Z',
    });
    expect(t.dueAt, DateTime.utc(2026, 11, 24, 6).toLocal());
    expect(t.dueAt!.isUtc, isFalse);
    expect(t.isDone, isFalse);
    expect(t.createdAt, DateTime.utc(2026, 11, 23).toLocal());
  });

  test('TaskDraft.toJson kirim UTC dan trim', () {
    final j = TaskDraft(title: ' Laporan ', description: '  ', dueAt: DateTime.utc(2026, 11, 24, 6).toLocal()).toJson();
    expect(j['due_at'], '2026-11-24T06:00:00.000Z');
    expect(j['title'], 'Laporan');
    expect(j['description'], isNull);
    expect(const TaskDraft(title: 'x').toJson()['due_at'], isNull);
  });

  test('copyWith isDone', () {
    final t = Task(id: 'a', title: 'a', isDone: false, createdAt: DateTime(2026));
    expect(t.copyWith(isDone: true).isDone, isTrue);
    expect(t.copyWith(isDone: true).title, 'a');
  });

  test('copyWith dapat mengosongkan courseId', () {
    final t = Task(id: 'a', title: 'a', courseId: 'c1', isDone: false, createdAt: DateTime(2026));
    expect(t.copyWith(clearCourse: true).courseId, isNull);
    expect(t.copyWith().courseId, 'c1');
  });
}
