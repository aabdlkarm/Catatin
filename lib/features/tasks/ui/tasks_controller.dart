import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../auth/domain/auth_repository.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/task.dart';
import '../domain/task_filter.dart';
import '../domain/task_repository.dart';

class TasksController extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(taskRepositoryProvider).fetchAll();
  }

  TaskRepository get _repo => ref.read(taskRepositoryProvider);

  void _replaceLocal(List<Task> Function(List<Task>) f) {
    final cur = state.value;
    if (cur != null) state = AsyncData(f(cur));
  }

  Future<void> add(TaskDraft d) async {
    await _repo.add(d);
    ref.invalidateSelf();
  }

  Future<void> edit(String id, TaskDraft d) async {
    await _repo.update(id, d);
    ref.invalidateSelf();
  }

  Future<void> toggle(Task t) async {
    await _repo.setDone(t.id, !t.isDone);
    _replaceLocal((l) => [for (final x in l) x.id == t.id ? x.copyWith(isDone: !t.isDone, completedAt: ref.read(clockProvider)()) : x]);
  }

  Future<void> remove(Task t) async {
    _replaceLocal((l) => l.where((x) => x.id != t.id).toList());
    try {
      await _repo.delete(t.id);
    } catch (_) {
      ref.invalidateSelf();
      rethrow;
    }
  }

  Future<void> restore(Task t) async {
    // Matkulnya mungkin sudah dihapus sejak tugas ini dihapus.
    final safe = sanitizeCourseId(ref.read(coursesControllerProvider), t.courseId) == t.courseId
        ? t
        : t.copyWith(clearCourse: true);
    await _repo.restore(safe);
    _replaceLocal((l) => [...l, safe]);
  }
}

final tasksControllerProvider = AsyncNotifierProvider<TasksController, List<Task>>(TasksController.new);

/// Filter cepat aktif di daftar tugas. Tidak terbawa ke akun lain.
class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() {
    ref.watch(currentUserIdProvider);
    return const TaskFilter();
  }

  void setStatus(TaskStatusFilter s) => state = state.withStatus(s);

  void setCourse(String? id) => state = state.withCourse(id);

  void reset() => state = const TaskFilter();
}

final taskFilterProvider = NotifierProvider<TaskFilterNotifier, TaskFilter>(TaskFilterNotifier.new);
