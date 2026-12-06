import 'package:catatin_app/features/progress/domain/study_session.dart';

class FakeStudySessionRepository implements StudySessionRepository {
  FakeStudySessionRepository([List<StudySession>? initial]) : items = [...?initial];

  final List<StudySession> items;

  @override
  Future<List<StudySession>> fetchAll() async => [...items]..sort((a, b) => b.startedAt.compareTo(a.startedAt));

  @override
  Future<void> add(StudySession s) async => items.add(s);
}

StudySession session(String id, DateTime at, {int seen = 5, int flipped = 3, int seconds = 300, String? courseId}) =>
    StudySession(
      id: id,
      courseId: courseId,
      startedAt: at,
      durationSeconds: seconds,
      cardsSeen: seen,
      cardsFlipped: flipped,
    );
