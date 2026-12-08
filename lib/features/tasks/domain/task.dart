import '../../../core/validation.dart';

class Subtask {
  const Subtask({required this.title, this.isDone = false});

  final String title;
  final bool isDone;

  Subtask copyWith({String? title, bool? isDone}) =>
      Subtask(title: title ?? this.title, isDone: isDone ?? this.isDone);

  factory Subtask.fromJson(Map<String, dynamic> j) => Subtask(
    title: j['title'] as String? ?? '',
    isDone: j['is_done'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {'title': title, 'is_done': isDone};
}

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
    this.isExam = false,
    this.subtasks = const [],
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

  /// Penanda tugas sebagai Ujian atau Kuis (terhubung ke Review H-1 Ujian).
  final bool isExam;

  /// Daftar langkah / sub-tugas interaktif.
  final List<Subtask> subtasks;

  /// Selisih hari kalender dari [now] menuju [dueAt] (0 = hari ini, 1 = besok).
  int? examDaysLeft(DateTime now) {
    if (!isExam || dueAt == null) return null;
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(dueAt!.year, dueAt!.month, dueAt!.day);
    return dueDay.difference(today).inDays;
  }

  factory Task.fromJson(Map<String, dynamic> j) => Task(
    id: j['id'] as String,
    title: j['title'] as String,
    description: j['description'] as String?,
    dueAt: j['due_at'] == null ? null : DateTime.parse(j['due_at'] as String).toLocal(),
    courseId: j['course_id'] as String?,
    isDone: j['is_done'] as bool? ?? false,
    createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
    completedAt: j['completed_at'] == null ? null : DateTime.parse(j['completed_at'] as String).toLocal(),
    isExam: j['is_exam'] as bool? ?? false,
    subtasks: (j['subtasks'] as List<dynamic>?)
            ?.map((e) => Subtask.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList() ??
        const [],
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
    'is_exam': isExam,
    'subtasks': [for (final s in subtasks) s.toJson()],
  };

  TaskDraft toDraft({List<Subtask>? subtasks}) => TaskDraft(
    title: title,
    description: description,
    dueAt: dueAt,
    courseId: courseId,
    isExam: isExam,
    subtasks: subtasks ?? this.subtasks,
  );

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
      isExam: isExam,
      subtasks: subtasks,
    );
  }
}

class TaskDraft {
  const TaskDraft({
    required this.title,
    this.description,
    this.dueAt,
    this.courseId,
    this.isExam = false,
    this.subtasks = const [],
  });

  final String title;
  final String? description;
  final DateTime? dueAt;
  final String? courseId;
  final bool isExam;
  final List<Subtask> subtasks;

  Map<String, dynamic> toJson() => {
    'title': title.trim(),
    'description': nullIfBlank(description),
    'due_at': dueAt?.toUtc().toIso8601String(),
    'course_id': courseId,
    'is_exam': isExam,
    'subtasks': [for (final s in subtasks) s.toJson()],
  };
}

/// Mengambil ID mata kuliah yang memiliki Ujian/Kuis aktif hari ini atau besok
/// agar otomatis masuk ke antrean Mode Review H-1 Ujian.
Set<String> examEveCourseIdsFromTasks(List<Task> tasks, DateTime now) {
  final ids = <String>{};
  for (final t in tasks) {
    if (t.isDone || !t.isExam || t.courseId == null) continue;
    final days = t.examDaysLeft(now);
    if (days != null && (days == 0 || days == 1)) {
      ids.add(t.courseId!);
    }
  }
  return ids;
}