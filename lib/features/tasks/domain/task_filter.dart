import '../../../core/format.dart';
import 'task.dart';

/// Filter cepat status di daftar tugas.
enum TaskStatusFilter { all, active, today, overdue, done }

class TaskFilter {
  const TaskFilter({this.status = TaskStatusFilter.all, this.courseId});

  final TaskStatusFilter status;

  /// null = semua mata kuliah.
  final String? courseId;

  bool get isActive => status != TaskStatusFilter.all || courseId != null;

  TaskFilter withStatus(TaskStatusFilter s) => TaskFilter(status: s, courseId: courseId);

  TaskFilter withCourse(String? id) => TaskFilter(status: status, courseId: id);

  @override
  bool operator ==(Object other) => other is TaskFilter && other.status == status && other.courseId == courseId;

  @override
  int get hashCode => Object.hash(status, courseId);
}

/// Saring [tasks] menurut [f]. "Hari ini" = belum selesai, deadline hari ini
/// dan belum lewat; "Terlambat" = belum selesai dan deadline sudah lewat.
List<Task> applyTaskFilter(List<Task> tasks, TaskFilter f, DateTime now) {
  final today = dateOnly(now);
  bool status(Task t) => switch (f.status) {
    TaskStatusFilter.all => true,
    TaskStatusFilter.active => !t.isDone,
    TaskStatusFilter.done => t.isDone,
    TaskStatusFilter.overdue => !t.isDone && t.dueAt != null && t.dueAt!.isBefore(now),
    TaskStatusFilter.today =>
      !t.isDone && t.dueAt != null && !t.dueAt!.isBefore(now) && dateOnly(t.dueAt!) == today,
  };
  return [
    for (final t in tasks)
      if (status(t) && (f.courseId == null || t.courseId == f.courseId)) t,
  ];
}
