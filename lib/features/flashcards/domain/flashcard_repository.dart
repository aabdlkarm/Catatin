import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_flashcard_repository.dart';
import 'flashcard.dart';

abstract class FlashcardRepository {
  /// Terbaru dibuat dulu.
  Future<List<Flashcard>> fetchAll();
  Future<void> add(FlashcardDraft d);
  Future<void> delete(String id);
  Future<void> deleteMany(Set<String> ids);
}

final flashcardRepositoryProvider = Provider<FlashcardRepository>(
  (ref) => LocalFlashcardRepository(ref.watch(localStoreProvider)),
);