import 'srs.dart';

class Flashcard {
  const Flashcard({
    required this.id,
    required this.front,
    required this.back,
    this.courseId,
    required this.createdAt,
    this.schedule = const CardSchedule(),
    this.reviewedAt,
  });

  final String id;
  final String front;
  final String back;
  final String? courseId;
  final DateTime createdAt;

  /// Jadwal pengulangan berjarak.
  final CardSchedule schedule;

  /// Waktu lokal penilaian terakhir (null = belum pernah).
  final DateTime? reviewedAt;

  bool isDue(DateTime now) => schedule.isDue(now);

  factory Flashcard.fromJson(Map<String, dynamic> j) => Flashcard(
    id: j['id'] as String,
    front: j['front'] as String,
    back: j['back'] as String,
    courseId: j['course_id'] as String?,
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    // Data lama tanpa kolom jadwal dianggap kartu baru.
    schedule: CardSchedule.fromJson(j),
    reviewedAt: j['reviewed_at'] == null ? null : DateTime.parse(j['reviewed_at'] as String).toLocal(),
  );

  Flashcard withReview(CardSchedule s, DateTime at) => Flashcard(
    id: id,
    front: front,
    back: back,
    courseId: courseId,
    createdAt: createdAt,
    schedule: s,
    reviewedAt: at,
  );
}

class FlashcardDraft {
  const FlashcardDraft({required this.front, required this.back, this.courseId});

  final String front;
  final String back;
  final String? courseId;

  /// Hanya isi kartu; jadwal tidak berubah saat kartu diedit.
  Map<String, dynamic> toJson() => {'front': front.trim(), 'back': back.trim(), 'course_id': courseId};
}

/// Kartu prioritas untuk Mode Review H-1 Ujian: milik mata kuliah besok
/// yang pernah Lupa (lapses > 0), Ragu (ease < default), atau sedang jatuh tempo.
bool isExamEveCard(Flashcard card, Set<String> tomorrowCourseIds, DateTime now) {
  if (card.courseId == null || !tomorrowCourseIds.contains(card.courseId)) return false;
  return card.schedule.lapses > 0 ||
      card.schedule.ease < CardSchedule.defaultEase ||
      card.isDue(now);
}