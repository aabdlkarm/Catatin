import '../../../core/storage/local_store.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';

class LocalTaskRepository implements TaskRepository {
  LocalTaskRepository(this._store, {this.clock = DateTime.now});

  final LocalStore _store;
  final DateTime Function() clock;

  static const _name = 'tasks';

  @override
  Future<List<Task>> fetchAll() async =>
      (await _store.readList(_name)).map(Task.fromJson).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> add(TaskDraft d) => _store.updateList(
    _name,
    (rows) => [
      ...rows,
      {...d.toJson(), 'id': newId(), 'is_done': false, 'created_at': clock().toUtc().toIso8601String()},
    ],
  );

  @override
  Future<void> update(String id, TaskDraft d) => _store.updateList(
    _name,
    (rows) => [
      for (final r in rows) r['id'] == id ? {...r, ...d.toJson()} : r,
    ],
  );

  @override
  Future<void> setDone(String id, bool done) => _store.updateList(
    _name,
    (rows) => [
      for (final r in rows)
        r['id'] == id
            ? {...r, 'is_done': done, 'completed_at': done ? clock().toUtc().toIso8601String() : null}
            : r,
    ],
  );

  @override
  Future<void> delete(String id) => _store.updateList(_name, (rows) => rows.where((r) => r['id'] != id).toList());

  @override
  Future<void> restore(Task t) =>
      _store.updateList(_name, (rows) => [...rows.where((r) => r['id'] != t.id), t.toRow()]);
}
