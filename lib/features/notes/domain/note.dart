import 'note_attachment.dart';

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    this.courseId,
    required this.updatedAt,
    this.attachments = const [],
    this.pinned = false,
  });

  final String id;
  final String title;
  final String content;
  final String? courseId;
  final DateTime updatedAt;
  final List<NoteAttachment> attachments;
  final bool pinned;

  factory Note.fromJson(Map<String, dynamic> j) => Note(
    id: j['id'] as String,
    title: j['title'] as String,
    content: j['content'] as String? ?? '',
    courseId: j['course_id'] as String?,
    updatedAt: DateTime.parse(j['updated_at'] as String).toLocal(),
    attachments: NoteAttachment.listFromJson(j['attachments']),
    pinned: (j['pinned'] as bool?) ?? false,
  );
}

class NoteDraft {
  const NoteDraft({
    required this.title,
    required this.content,
    this.courseId,
    this.attachments = const [],
    this.pinned = false,
  });

  final String title;

  /// Tidak di-trim: spasi dan baris kosong bagian dari tulisan pengguna.
  final String content;
  final String? courseId;
  final List<NoteAttachment> attachments;
  final bool pinned;

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    'content': content,
    'course_id': courseId,
    'attachments': [for (final a in attachments) a.toJson()],
    'pinned': pinned,
  };
}