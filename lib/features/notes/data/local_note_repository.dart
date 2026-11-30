import '../../../core/storage/local_store.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';

class LocalNoteRepository implements NoteRepository {
  LocalNoteRepository(this._store, {this.clock = DateTime.now});

  final LocalStore _store;
  final DateTime Function() clock;

  static const _name = 'notes';

  String _now() => clock().toUtc().toIso8601String();

  @override
  Future<List<Note>> fetchAll() async =>
      (await _store.readList(_name)).map(Note.fromJson).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Future<void> add(NoteDraft d) => _store.updateList(_name, (rows) {
    final now = _now();
    return [
      ...rows,
      {...d.toJson(), 'id': newId(), 'created_at': now, 'updated_at': now},
    ];
  });

  @override
  Future<void> update(String id, NoteDraft d) => _store.updateList(_name, (rows) {
    final now = _now();
    return [
      for (final r in rows) r['id'] == id ? {...r, ...d.toJson(), 'updated_at': now} : r,
    ];
  });

  @override
  Future<void> delete(String id) => _store.updateList(_name, (rows) => rows.where((r) => r['id'] != id).toList());
}
