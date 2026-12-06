import 'package:catatin_app/features/tasks/domain/task_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_task_repository.dart';

void main() {
  final now = DateTime(2026, 11, 23, 10);
  final tasks = [
    task('late', due: DateTime(2026, 11, 22)),
    task('today', due: DateTime(2026, 11, 23, 20), courseId: 'c1'),
    task('later', due: DateTime(2026, 11, 30), courseId: 'c1'),
    task('nodate'),
    task('done', done: true, due: DateTime(2026, 11, 20), courseId: 'c1'),
  ];
  List<String> ids(TaskFilter f) => applyTaskFilter(tasks, f, now).map((t) => t.id).toList();

  test('status', () {
    expect(ids(const TaskFilter()), ['late', 'today', 'later', 'nodate', 'done']);
    expect(ids(const TaskFilter(status: TaskStatusFilter.active)), ['late', 'today', 'later', 'nodate']);
    expect(ids(const TaskFilter(status: TaskStatusFilter.today)), ['today']);
    expect(ids(const TaskFilter(status: TaskStatusFilter.overdue)), ['late']);
    expect(ids(const TaskFilter(status: TaskStatusFilter.done)), ['done']);
  });

  test('matkul digabung dengan status', () {
    expect(ids(const TaskFilter(courseId: 'c1')), ['today', 'later', 'done']);
    expect(ids(const TaskFilter(status: TaskStatusFilter.active, courseId: 'c1')), ['today', 'later']);
    expect(const TaskFilter().isActive, isFalse);
    expect(const TaskFilter(courseId: 'c1').isActive, isTrue);
  });
}
