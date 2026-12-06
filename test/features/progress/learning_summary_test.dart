import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';
import 'package:catatin_app/features/progress/domain/learning_summary.dart';
import 'package:catatin_app/features/progress/domain/study_session.dart';
import 'package:catatin_app/features/progress/ui/progress_screen.dart';
import 'package:catatin_app/features/tasks/domain/task.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_flashcard_repository.dart';
import '../../fakes/fake_note_repository.dart';
import '../../fakes/fake_study_session_repository.dart';
import '../../fakes/fake_task_repository.dart';
import '../../helpers/pump_app.dart';

Task doneAt(String id, DateTime at, {String? courseId}) => Task(
  id: id,
  title: id,
  courseId: courseId,
  isDone: true,
  createdAt: DateTime(2026, 11, 1),
  completedAt: at,
);

void main() {
  final now = DateTime(2026, 11, 23, 18);

  LearningSummary build({
    List<Task> tasks = const [],
    List<StudySession> sessions = const [],
    List<Course> courses = const [],
  }) => buildLearningSummary(
    now: now,
    tasks: tasks,
    courses: courses,
    cards: [card('f1', 'a', 'b', courseId: 'c1'), card('f2', 'c', 'd')],
    notes: [note('n1', 'x', courseId: 'c1')],
    sessions: sessions,
  );

  test('streak dari sesi belajar dan tugas selesai', () {
    final s = build(
      sessions: [session('s1', DateTime(2026, 11, 23, 9)), session('s2', DateTime(2026, 11, 22, 20))],
      tasks: [doneAt('t1', DateTime(2026, 11, 21, 7)), doneAt('t2', DateTime(2026, 11, 19, 7))],
    );
    expect(s.streakDays, 3); // 21, 22, 23 (19 terputus oleh 20)
    expect(s.activeToday, isTrue);
  });

  test('streak tetap hidup bila hari ini belum aktif', () {
    final s = build(sessions: [session('s1', DateTime(2026, 11, 22, 9)), session('s2', DateTime(2026, 11, 21, 9))]);
    expect(s.streakDays, 2);
    expect(s.activeToday, isFalse);
    expect(build(sessions: [session('s1', DateTime(2026, 11, 20, 9))]).streakDays, 0);
  });

  test('statistik 7 hari dan per matkul', () {
    final s = build(
      courses: [kalkulus],
      sessions: [
        session('s1', DateTime(2026, 11, 23, 9), seen: 4, seconds: 120, courseId: 'c1'),
        session('s2', DateTime(2026, 11, 23, 15), seen: 6, seconds: 240),
        session('s3', DateTime(2026, 11, 17, 9), seen: 2, seconds: 60), // hari pertama jendela
        session('old', DateTime(2026, 11, 10, 9), seen: 50), // di luar 7 hari
      ],
      tasks: [
        doneAt('t1', DateTime(2026, 11, 22), courseId: 'c1'),
        task('t2', courseId: 'c1'),
        doneAt('t3', DateTime(2026, 11, 1)),
      ],
    );
    expect(s.days.first, DateTime(2026, 11, 17));
    expect(s.days.last, dateOnly(now));
    expect(s.cardsPerDay, [2, 0, 0, 0, 0, 0, 10]);
    expect(s.cardsThisWeek, 12);
    expect(s.minutesThisWeek, 7);
    expect(s.sessionsThisWeek, 3);
    expect(s.tasksDoneThisWeek, 1);
    expect(s.tasksDone, 2);
    expect(s.tasksTotal, 3);
    final c = s.courses.single;
    expect((c.tasksDone, c.tasksTotal, c.cards, c.notes, c.studySessions), (1, 2, 1, 1, 1));
    expect(c.taskRatio, 0.5);
  });

  testWidgets('layar ringkasan belajar', (t) async {
    await pumpApp(
      t,
      const ProgressScreen(),
      overrides: [
        taskRepositoryProvider.overrideWithValue(FakeTaskRepository([doneAt('t1', DateTime(2026, 11, 23, 8))])),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository([card('f1', 'a', 'b')])),
        noteRepositoryProvider.overrideWithValue(FakeNoteRepository()),
        studySessionRepositoryProvider.overrideWithValue(
          FakeStudySessionRepository([session('s1', DateTime(2026, 11, 22, 9), seen: 8)]),
        ),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await t.pumpAndSettle();
    expect(find.text('Ringkasan Belajar'), findsOneWidget);
    expect(find.text('2 hari berturut-turut'), findsOneWidget);
    expect(find.text('Hari ini sudah tercatat. Mantap!'), findsOneWidget);
    expect(find.text('Kartu dipelajari'), findsOneWidget);
    await t.scrollUntilVisible(find.text('Kalkulus'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Kalkulus'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
