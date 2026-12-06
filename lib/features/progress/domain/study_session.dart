import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_study_session_repository.dart';

/// Satu sesi mode belajar flashcard.
class StudySession {
  const StudySession({
    required this.id,
    this.courseId,
    required this.startedAt,
    required this.durationSeconds,
    required this.cardsSeen,
    required this.cardsFlipped,
  });

  final String id;

  /// Filter matkul saat belajar; null = semua kartu.
  final String? courseId;

  /// Waktu lokal.
  final DateTime startedAt;
  final int durationSeconds;

  /// Jumlah kartu berbeda yang dibuka.
  final int cardsSeen;

  /// Jumlah kartu berbeda yang dibalik (jawaban dilihat).
  final int cardsFlipped;

  factory StudySession.fromJson(Map<String, dynamic> j) => StudySession(
    id: j['id'] as String,
    courseId: j['course_id'] as String?,
    startedAt: DateTime.parse(j['started_at'] as String).toLocal(),
    durationSeconds: (j['duration_seconds'] as num?)?.toInt() ?? 0,
    cardsSeen: (j['cards_seen'] as num?)?.toInt() ?? 0,
    cardsFlipped: (j['cards_flipped'] as num?)?.toInt() ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'course_id': courseId,
    'started_at': startedAt.toUtc().toIso8601String(),
    'duration_seconds': durationSeconds,
    'cards_seen': cardsSeen,
    'cards_flipped': cardsFlipped,
  };
}

abstract class StudySessionRepository {
  /// Terbaru dulu.
  Future<List<StudySession>> fetchAll();
  Future<void> add(StudySession s);
}

final studySessionRepositoryProvider = Provider<StudySessionRepository>(
  (ref) => LocalStudySessionRepository(ref.watch(localStoreProvider)),
);
