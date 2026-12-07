import 'package:catatin_app/features/tasks/domain/task.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository([List<Task>? initial]) : items = [...?initial];

  final List<Task> items;
  final added = <TaskDraft>[];
  final updated = <(String, TaskDraft)>[];
  final doneCalls = <(String, bool)>[];
  final deleted = <String>[];
  final restored = <Task>[];
  bool failFetch = false;
  int fetchCalls = 0;
  Duration? latency;
  bool failRestore = false;
  bool failWrite = false;

  @override
  Future<List<Task>> fetchAll() async {
    fetchCalls++;
    if (failFetch) throw Exception('fetch gagal');
    return [...items];
  }

  @override
  Future<void> add(TaskDraft d) async {
    if (failWrite) throw Exception('write gagal');
    added.add(d);
    items.add(
      Task(
        id: 't${items.length + 1}',
        title: d.title.trim(),
        description: d.description,
        dueAt: d.dueAt,
        courseId: d.courseId,
        isDone: false,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> update(String id, TaskDraft d) async {
    if (failWrite) throw Exception('write gagal');
    updated.add((id, d));
    final i = items.indexWhere((t) => t.id == id);
    if (i < 0) return;
    final old = items[i];
    items[i] = Task(
      id: id,
      title: d.title.trim(),
      description: d.description,
      dueAt: d.dueAt,
      courseId: d.courseId,
      isDone: old.isDone,
      createdAt: old.createdAt,
      completedAt: old.completedAt,
    );
  }

  @override
  Future<void> setDone(String id, bool done) async {
    if (failWrite) throw Exception('write gagal');
    doneCalls.add((id, done));
    final i = items.indexWhere((t) => t.id == id);
    items[i] = items[i].copyWith(isDone: done);
  }

  @override
  Future<void> delete(String id) async {
    if (latency != null) await Future<void>.delayed(latency!);
    if (failWrite) throw Exception('write gagal');
    deleted.add(id);
    items.removeWhere((t) => t.id == id);
  }

  @override
  Future<void> restore(Task t) async {
    if (latency != null) await Future<void>.delayed(latency!);
    if (failRestore) throw Exception('restore gagal');
    restored.add(t);
    items.add(t);
  }
}

Task task(String id, {DateTime? due, bool done = false, DateTime? created, String? courseId, String? title}) => Task(
  id: id,
  title: title ?? id,
  dueAt: due,
  courseId: courseId,
  isDone: done,
  createdAt: created ?? DateTime(2026, 11, 1),
);
