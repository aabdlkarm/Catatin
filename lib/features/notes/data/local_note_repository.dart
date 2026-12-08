import '../../../core/storage/local_store.dart';
import 'attachment_store.dart';
import '../domain/note.dart';
import '../domain/note_attachment.dart';
import '../domain/note_repository.dart';

class LocalNoteRepository implements NoteRepository {
  LocalNoteRepository(this._store, {this.clock = DateTime.now}) : _files = AttachmentStore(_store);

  final LocalStore _store;
  final AttachmentStore _files;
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
  Future<void> update(String id, NoteDraft d) async {
    var removed = <NoteAttachment>[];
    await _store.updateList(_name, (rows) {
      final now = _now();
      final out = <Map<String, dynamic>>[];
      for (final r in rows) {
        if (r['id'] != id) {
          out.add(r);
          continue;
        }
        // Lampiran yang dibuang dari catatan ini; berkasnya dihapus setelah data tersimpan.
        removed = [
          for (final a in NoteAttachment.listFromJson(r['attachments']))
            if (!d.attachments.any((n) => n.id == a.id)) a,
        ];
        out.add({...r, ...d.toJson(), 'updated_at': now});
      }
      return out;
    });
    await _files.deleteAll(removed);
  }

  @override
  Future<void> delete(String id) async {
    var removed = <NoteAttachment>[];
    await _store.updateList(_name, (rows) {
      for (final r in rows) {
        if (r['id'] == id) removed = NoteAttachment.listFromJson(r['attachments']);
      }
      return rows.where((r) => r['id'] != id).toList();
    });
    await _files.deleteAll(removed);
  }
}
