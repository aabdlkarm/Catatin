import '../../../core/storage/local_store.dart';
import '../domain/study_session.dart';

class LocalStudySessionRepository implements StudySessionRepository {
  LocalStudySessionRepository(this._store);

  final LocalStore _store;

  static const name = 'study_sessions';

  /// Riwayat dibatasi agar file tetap kecil (± 2 tahun belajar harian).
  static const maxSessions = 1000;

  @override
  Future<List<StudySession>> fetchAll() async =>
      (await _store.readList(name)).map(StudySession.fromJson).toList()
        ..sort((a, b) => b.startedAt.compareTo(a.startedAt));

  @override
  Future<void> add(StudySession s) => _store.updateList(name, (rows) {
    final next = [...rows, s.toJson()];
    return next.length > maxSessions ? next.sublist(next.length - maxSessions) : next;
  });
}
