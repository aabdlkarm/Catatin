class Note {
  const Note({required this.id, required this.title, required this.content, this.courseId, required this.updatedAt});

  final String id;
  final String title;
  final String content;
  final String? courseId;
  final DateTime updatedAt;

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id: j['id'] as String,
    title: j['title'] as String,
    content: j['content'] as String? ?? '',
    courseId: j['course_id'] as String?,
    updatedAt: DateTime.parse(j['updated_at'] as String).toLocal(),
  );
}

class NoteDraft {
  const NoteDraft({required this.title, required this.content, this.courseId});

  final String title;

  /// Tidak di-trim: spasi dan baris kosong bagian dari tulisan pengguna.
  final String content;
  final String? courseId;

  Map<String, dynamic> toJson() => {'title': title.trim(), 'content': content, 'course_id': courseId};
}
