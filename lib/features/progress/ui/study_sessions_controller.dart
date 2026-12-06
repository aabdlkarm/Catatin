import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/study_session.dart';

class StudySessionsController extends AsyncNotifier<List<StudySession>> {
  @override
  Future<List<StudySession>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(studySessionRepositoryProvider).fetchAll();
  }

  /// Catat sesi belajar. Sesi tanpa kartu dibuka diabaikan.
  Future<void> record({
    required String? courseId,
    required DateTime startedAt,
    required DateTime endedAt,
    required int cardsSeen,
    required int cardsFlipped,
  }) async {
    if (cardsSeen <= 0) return;
    final session = StudySession(
      id: newId(),
      courseId: courseId,
      startedAt: startedAt,
      durationSeconds: endedAt.difference(startedAt).inSeconds.clamp(0, 6 * 3600),
      cardsSeen: cardsSeen,
      cardsFlipped: cardsFlipped,
    );
    await ref.read(studySessionRepositoryProvider).add(session);
    final cur = state.value;
    if (cur != null) state = AsyncData([session, ...cur]);
  }
}

final studySessionsControllerProvider = AsyncNotifierProvider<StudySessionsController, List<StudySession>>(
  StudySessionsController.new,
);
