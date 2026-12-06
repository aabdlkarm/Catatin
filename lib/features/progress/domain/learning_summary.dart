import '../../../core/format.dart';
import '../../courses/domain/course.dart';
import '../../flashcards/domain/flashcard.dart';
import '../../notes/domain/note.dart';
import '../../tasks/domain/task.dart';
import 'study_session.dart';

/// Progres satu mata kuliah.
class CourseProgress {
  const CourseProgress({
    required this.course,
    required this.tasksTotal,
    required this.tasksDone,
    required this.cards,
    required this.studySessions,
    required this.notes,
  });

  final Course course;
  final int tasksTotal;
  final int tasksDone;
  final int cards;

  /// Jumlah sesi belajar yang difilter ke matkul ini.
  final int studySessions;
  final int notes;

  double get taskRatio => tasksTotal == 0 ? 0 : tasksDone / tasksTotal;

  bool get absenceLimitReached => course.maxAbsences != null && course.absentCount >= course.maxAbsences!;
}

class LearningSummary {
  const LearningSummary({
    required this.streakDays,
    required this.activeToday,
    required this.days,
    required this.cardsPerDay,
    required this.cardsThisWeek,
    required this.minutesThisWeek,
    required this.sessionsThisWeek,
    required this.tasksDoneThisWeek,
    required this.tasksTotal,
    required this.tasksDone,
    required this.cardsTotal,
    required this.notesTotal,
    required this.coursesTotal,
    required this.courses,
  });

  /// Hari aktif berturut-turut, berakhir hari ini (atau kemarin bila hari ini belum aktif).
  final int streakDays;
  final bool activeToday;

  /// 7 tanggal terakhir, terlama → hari ini.
  final List<DateTime> days;
  final List<int> cardsPerDay;
  final int cardsThisWeek;
  final int minutesThisWeek;
  final int sessionsThisWeek;
  final int tasksDoneThisWeek;
  final int tasksTotal;
  final int tasksDone;
  final int cardsTotal;
  final int notesTotal;
  final int coursesTotal;
  final List<CourseProgress> courses;

  double get taskRatio => tasksTotal == 0 ? 0 : tasksDone / tasksTotal;

  bool get isEmpty => tasksTotal == 0 && cardsTotal == 0 && notesTotal == 0 && coursesTotal == 0;
}

/// Hitung ringkasan belajar pada waktu [now]. Hari "aktif" = ada sesi belajar
/// flashcard atau tugas yang diselesaikan pada tanggal itu (waktu lokal).
LearningSummary buildLearningSummary({
  required DateTime now,
  required List<Task> tasks,
  required List<Course> courses,
  required List<Flashcard> cards,
  required List<Note> notes,
  required List<StudySession> sessions,
}) {
  final today = dateOnly(now);
  final days = [for (var i = 6; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
  final weekStart = days.first;

  final activeDays = <DateTime>{
    for (final s in sessions) dateOnly(s.startedAt),
    for (final t in tasks)
      if (t.isDone && t.completedAt != null) dateOnly(t.completedAt!),
  };
  final activeToday = activeDays.contains(today);
  var cursor = activeToday ? today : DateTime(today.year, today.month, today.day - 1);
  var streak = 0;
  while (activeDays.contains(cursor)) {
    streak++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }

  final weekSessions = sessions.where((s) => !dateOnly(s.startedAt).isBefore(weekStart) && !s.startedAt.isAfter(now));
  final cardsPerDay = [
    for (final d in days) weekSessions.where((s) => dateOnly(s.startedAt) == d).fold(0, (a, s) => a + s.cardsSeen),
  ];
  final seconds = weekSessions.fold(0, (a, s) => a + s.durationSeconds);

  final courseList = [
    for (final c in courses)
      CourseProgress(
        course: c,
        tasksTotal: tasks.where((t) => t.courseId == c.id).length,
        tasksDone: tasks.where((t) => t.courseId == c.id && t.isDone).length,
        cards: cards.where((f) => f.courseId == c.id).length,
        studySessions: sessions.where((s) => s.courseId == c.id).length,
        notes: notes.where((n) => n.courseId == c.id).length,
      ),
  ];

  return LearningSummary(
    streakDays: streak,
    activeToday: activeToday,
    days: days,
    cardsPerDay: cardsPerDay,
    cardsThisWeek: cardsPerDay.fold(0, (a, b) => a + b),
    minutesThisWeek: (seconds / 60).round(),
    sessionsThisWeek: weekSessions.length,
    tasksDoneThisWeek: tasks
        .where((t) => t.isDone && t.completedAt != null && !dateOnly(t.completedAt!).isBefore(weekStart))
        .length,
    tasksTotal: tasks.length,
    tasksDone: tasks.where((t) => t.isDone).length,
    cardsTotal: cards.length,
    notesTotal: notes.length,
    coursesTotal: courses.length,
    courses: courseList,
  );
}
