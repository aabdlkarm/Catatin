import 'note_attachment.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.courseId,
    required this.updatedAt,
    this.attachments = const [],
  });

  final String id;
  final String title;
  final String content;
  final String? courseId;
  final DateTime updatedAt;
  final List<NoteAttachment> attachments;

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id: j['id'] as String,
    title: j['title'] as String,
    content: j['content'] as String? ?? '',
    courseId: j['course_id'] as String?,
    updatedAt: DateTime.parse(j['updated_at'] as String).toLocal(),
    attachments: NoteAttachment.listFromJson(j['attachments']),
  );
}

class NoteDraft {
  const NoteDraft({required this.title, required this.content, this.courseId, this.attachments = const []});

  final String title;

  /// Tidak di-trim: spasi dan baris kosong bagian dari tulisan pengguna.
  final String content;
  final String? courseId;
  final List<NoteAttachment> attachments;

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    'content': content,
    'course_id': courseId,
    'attachments': [for (final a in attachments) a.toJson()],
  };
}
