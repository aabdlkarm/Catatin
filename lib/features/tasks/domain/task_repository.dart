import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_task_repository.dart';
import 'task.dart';

abstract class TaskRepository {
  Future<List<Task>> fetchAll();
  Future<void> add(TaskDraft d);

  /// Ubah judul, deskripsi, deadline, dan matkul. Status selesai tetap.
  Future<void> update(String id, TaskDraft d);
  Future<void> setDone(String id, bool done);
  Future<void> delete(String id);

  /// Insert ulang dengan id yang sama (untuk Urungkan).
  Future<void> restore(Task t);
}

final taskRepositoryProvider = Provider<TaskRepository>((ref) => LocalTaskRepository(ref.watch(localStoreProvider)));
