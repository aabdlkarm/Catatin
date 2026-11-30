import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_note_repository.dart';
import 'note.dart';

abstract class NoteRepository {
  /// Urut terakhir diubah dulu.
  Future<List<Note>> fetchAll();
  Future<void> add(NoteDraft d);
  Future<void> update(String id, NoteDraft d);
  Future<void> delete(String id);
}

final noteRepositoryProvider = Provider<NoteRepository>((ref) => LocalNoteRepository(ref.watch(localStoreProvider)));
