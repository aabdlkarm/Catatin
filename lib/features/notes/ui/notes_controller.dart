import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_repository.dart';
import '../domain/note.dart';
import '../domain/note_repository.dart';

class NotesController extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(noteRepositoryProvider).fetchAll();
  }

  NoteRepository get _repo => ref.read(noteRepositoryProvider);

  Future<void> add(NoteDraft d) async {
    await _repo.add(d);
    ref.invalidateSelf();
  }

  Future<void> edit(String id, NoteDraft d) async {
    await _repo.update(id, d);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
  }
}

final notesControllerProvider = AsyncNotifierProvider<NotesController, List<Note>>(NotesController.new);
