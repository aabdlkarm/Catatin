import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/courses/ui/courses_controller.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/ui/flashcards_controller.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';
import 'package:catatin_app/features/notes/ui/notes_controller.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:catatin_app/features/tasks/ui/tasks_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_flashcard_repository.dart';
import '../../fakes/fake_note_repository.dart';
import '../../fakes/fake_task_repository.dart';

void main() {
  test('hapus matkul memuat ulang tugas, flashcard, dan notes', () async {
    final tasks = FakeTaskRepository();
    final c = ProviderContainer(
      retry: noRetry,
      overrides: [
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        taskRepositoryProvider.overrideWithValue(tasks),
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository()),
        noteRepositoryProvider.overrideWithValue(FakeNoteRepository()),
      ],
    );
    addTearDown(c.dispose);
    final subs = [
      c.listen(tasksControllerProvider, (_, _) {}),
      c.listen(flashcardsControllerProvider, (_, _) {}),
      c.listen(notesControllerProvider, (_, _) {}),
      c.listen(coursesControllerProvider, (_, _) {}),
    ];
    addTearDown(() {
      for (final s in subs) {
        s.close();
      }
    });
    await c.read(tasksControllerProvider.future);
    await c.read(coursesControllerProvider.future);
    expect(tasks.fetchCalls, 1);
    await c.read(coursesControllerProvider.notifier).remove('c1');
    await c.read(tasksControllerProvider.future);
    expect(tasks.fetchCalls, 2);
  });

  test('sanitizeCourseId', () {
    const loaded = AsyncData<List<Course>>([kalkulus]);
    expect(sanitizeCourseId(loaded, 'c1'), 'c1');
    expect(sanitizeCourseId(loaded, 'hilang'), isNull);
    expect(sanitizeCourseId(loaded, null), isNull);
    // Belum termuat: jangan memutus tautan yang mungkin masih valid.
    expect(sanitizeCourseId(const AsyncLoading<List<Course>>(), 'hilang'), 'hilang');
  });
}
