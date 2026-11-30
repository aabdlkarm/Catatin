import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';
import 'package:catatin_app/features/profile/domain/profile_repository.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:flutter_riverpod/misc.dart';

import '../fakes/fake_course_repository.dart';
import '../fakes/fake_flashcard_repository.dart';
import '../fakes/fake_note_repository.dart';
import '../fakes/fake_profile_repository.dart';
import '../fakes/fake_task_repository.dart';

/// Override agar tab-tab di router bisa dirender tanpa penyimpanan lokal.
List<Override> routerTestOverrides() => [
  courseRepositoryProvider.overrideWithValue(FakeCourseRepository()),
  taskRepositoryProvider.overrideWithValue(FakeTaskRepository()),
  flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository()),
  noteRepositoryProvider.overrideWithValue(FakeNoteRepository()),
  profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
];
