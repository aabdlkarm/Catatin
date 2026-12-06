import '../../../core/validation.dart';

class Task {
  const Task({
    required this.id,
    required this.title,
    this.description,
    this.dueAt,
    this.courseId,
    required this.isDone,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String? description;

  /// Waktu lokal.
  final DateTime? dueAt;
  final String? courseId;
  final bool isDone;
  final DateTime createdAt;

  /// Waktu lokal saat ditandai selesai (null bila belum / data lama).
  final DateTime? completedAt;

  factory Task.fromJson(Map<String, dynamic> j) => Task(
    id: j['id'] as String,
    title: j['title'] as String,
    description: j['description'] as String?,
    dueAt: j['due_at'] == null ? null : DateTime.parse(j['due_at'] as String).toLocal(),
    courseId: j['course_id'] as String?,
    isDone: j['is_done'] as bool? ?? false,
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    completedAt: j['completed_at'] == null ? null : DateTime.parse(j['completed_at'] as String).toLocal(),
  );

  /// Baris lengkap, dipakai untuk mengembalikan tugas yang dihapus (Urungkan).
  Map<String, dynamic> toRow() => {
    'id': id,
    'title': title,
    'description': description,
    'due_at': dueAt?.toUtc().toIso8601String(),
    'course_id': courseId,
    'is_done': isDone,
    'created_at': createdAt.toUtc().toIso8601String(),
    'completed_at': completedAt?.toUtc().toIso8601String(),
  };

  /// [completedAt] dipakai saat [isDone] berubah; menandai belum selesai menghapusnya.
  Task copyWith({bool? isDone, DateTime? completedAt, bool clearCourse = false}) {
    final done = isDone ?? this.isDone;
    return Task(
      id: id,
      title: title,
      description: description,
      dueAt: dueAt,
      courseId: clearCourse ? null : courseId,
      isDone: done,
      createdAt: createdAt,
      completedAt: done ? (completedAt ?? this.completedAt) : null,
    );
  }
}

class TaskDraft {
  const TaskDraft({required this.title, this.description, this.dueAt, this.courseId});

  final String title;
  final String? description;
  final DateTime? dueAt;
  final String? courseId;

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    'description': nullIfBlank(description),
    'due_at': dueAt?.toUtc().toIso8601String(),
    'course_id': courseId,
  };
}
