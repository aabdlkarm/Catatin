import 'package:catatin_app/features/notes/domain/note.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository([List<Note>? initial]) : items = [...?initial];

  final List<Note> items;
  final added = <NoteDraft>[];
  final updated = <(String, NoteDraft)>[];
  final deleted = <String>[];
  bool failFetch = false;
  bool failWrite = false;

  @override
  Future<List<Note>> fetchAll() async {
    if (failFetch) throw Exception('fetch gagal');
    return [...items]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  @override
  Future<void> add(NoteDraft d) async {
    if (failWrite) throw Exception('write gagal');
    added.add(d);
    items.add(
      Note(
        id: 'n${items.length + 1}',
        title: d.title.trim(),
        content: d.content,
        courseId: d.courseId,
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> update(String id, NoteDraft d) async {
    if (failWrite) throw Exception('write gagal');
    updated.add((id, d));
  }

  @override
  Future<void> delete(String id) async {
    if (failWrite) throw Exception('write gagal');
    deleted.add(id);
    items.removeWhere((n) => n.id == id);
  }
}

Note note(String id, String title, {String content = '', DateTime? updated, String? courseId}) =>
    Note(id: id, title: title, content: content, courseId: courseId, updatedAt: updated ?? DateTime(2026, 11, 1));
