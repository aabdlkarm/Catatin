import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_flashcard_repository.dart';
import 'flashcard.dart';
import 'srs.dart';

abstract class FlashcardRepository {
  /// Terbaru dibuat dulu.
  Future<List<Flashcard>> fetchAll();
  Future<void> add(FlashcardDraft d);

  /// Ubah isi kartu; jadwal pengulangan tetap.
  Future<void> update(String id, FlashcardDraft d);

  /// Simpan hasil penilaian di mode belajar.
  Future<void> saveReview(String id, CardSchedule s, DateTime reviewedAt);
  Future<void> delete(String id);
  Future<void> deleteMany(Set<String> ids);
}

final flashcardRepositoryProvider = Provider<FlashcardRepository>(
  (ref) => LocalFlashcardRepository(ref.watch(localStoreProvider)),
);
