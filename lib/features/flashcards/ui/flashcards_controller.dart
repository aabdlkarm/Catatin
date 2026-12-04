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

  Future<void> removeMany(Set<String> ids) async {
    if (ids.isEmpty) return;
    await _repo.deleteMany(ids);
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

class FlashcardSelectionState {
  const FlashcardSelectionState({this.active = false, this.selectedIds = const {}});

  final bool active;
  final Set<String> selectedIds;
}

class FlashcardSelectionNotifier extends Notifier<FlashcardSelectionState> {
  @override
  FlashcardSelectionState build() {
    ref.watch(currentUserIdProvider);
    return const FlashcardSelectionState();
  }

  void enter([String? initialId]) {
    state = FlashcardSelectionState(
      active: true,
      selectedIds: initialId == null ? {} : {initialId},
    );
  }

  void toggle(String id) {
    final next = {...state.selectedIds};
    if (!next.remove(id)) {
      next.add(id);
    }
    state = FlashcardSelectionState(
      active: next.isNotEmpty,
      selectedIds: next,
    );
  }

  void selectAll(Iterable<String> ids) {
    state = FlashcardSelectionState(
      active: true,
      selectedIds: ids.toSet(),
    );
  }

  void clear() {
    state = const FlashcardSelectionState();
  }
}

final flashcardSelectionProvider = NotifierProvider<FlashcardSelectionNotifier, FlashcardSelectionState>(
  FlashcardSelectionNotifier.new,
);