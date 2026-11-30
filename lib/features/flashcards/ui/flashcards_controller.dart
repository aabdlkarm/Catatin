import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_repository.dart';
import '../domain/flashcard.dart';
import '../domain/flashcard_repository.dart';

class FlashcardsController extends AsyncNotifier<List<Flashcard>> {
  @override
  Future<List<Flashcard>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(flashcardRepositoryProvider).fetchAll();
  }

  FlashcardRepository get _repo => ref.read(flashcardRepositoryProvider);

  Future<void> add(FlashcardDraft d) async {
    await _repo.add(d);
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
  }
}

final flashcardsControllerProvider = AsyncNotifierProvider<FlashcardsController, List<Flashcard>>(
  FlashcardsController.new,
);

/// Filter matkul aktif (courseId), null = semua.
class FlashcardFilter extends Notifier<String?> {
  @override
  String? build() {
    // Filter tidak terbawa ke akun lain.
    ref.watch(currentUserIdProvider);
    return null;
  }

  void set(String? courseId) => state = courseId;
}

final flashcardFilterProvider = NotifierProvider<FlashcardFilter, String?>(FlashcardFilter.new);
