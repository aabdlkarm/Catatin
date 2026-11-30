class Flashcard {
  const Flashcard({required this.id, required this.front, required this.back, this.courseId, required this.createdAt});

  final String id;
  final String front;
  final String back;
  final String? courseId;
  final DateTime createdAt;

  factory Flashcard.fromJson(Map<String, dynamic> j) => Flashcard(
    id: j['id'] as String,
    front: j['front'] as String,
    back: j['back'] as String,
    courseId: j['course_id'] as String?,
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
  );
}

class FlashcardDraft {
  const FlashcardDraft({required this.front, required this.back, this.courseId});

  final String front;
  final String back;
  final String? courseId;

  Map<String, dynamic> toJson() => {'front': front.trim(), 'back': back.trim(), 'course_id': courseId};
}
