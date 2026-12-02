import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_repository.dart';
import '../../flashcards/ui/flashcards_controller.dart';
import '../../notes/ui/notes_controller.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/course.dart';
import '../domain/course_repository.dart';

class CoursesController extends AsyncNotifier<List<Course>> {
  @override
  Future<List<Course>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(courseRepositoryProvider).fetchAll();
  }

  CourseRepository get _repo => ref.read(courseRepositoryProvider);

  Future<void> add(CourseDraft d) async {
    await _repo.add(d);
    ref.invalidateSelf();
  }

  Future<void> edit(String id, CourseDraft d) async {
    await _repo.update(id, d);
    ref.invalidateSelf();
  }

  Future<void> incrementAbsence(String id) async {
    final list = state.value ?? const [];
    final course = list.where((c) => c.id == id).firstOrNull;
    if (course == null) return;
    await _repo.update(id, course.toDraft().copyWith(absentCount: course.absentCount + 1));
    ref.invalidateSelf();
  }

  Future<void> decrementAbsence(String id) async {
    final list = state.value ?? const [];
    final course = list.where((c) => c.id == id).firstOrNull;
    if (course == null || course.absentCount <= 0) return;
    await _repo.update(id, course.toDraft().copyWith(absentCount: course.absentCount - 1));
    ref.invalidateSelf();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    ref.invalidateSelf();
    // Server mengosongkan course_id terkait; muat ulang agar cache tidak basi.
    ref
      ..invalidate(tasksControllerProvider)
      ..invalidate(flashcardsControllerProvider)
      ..invalidate(notesControllerProvider);
  }
}

final coursesControllerProvider = AsyncNotifierProvider<CoursesController, List<Course>>(CoursesController.new);

/// Buang id matkul yang sudah tidak ada. Selama daftar matkul belum termuat,
/// id dibiarkan apa adanya agar tautan yang masih valid tidak terputus.
String? sanitizeCourseId(AsyncValue<List<Course>> courses, String? id) {
  if (id == null || !courses.hasValue) return id;
  return courses.requireValue.any((c) => c.id == id) ? id : null;
}

/// Peta id → Course untuk menampilkan nama matkul di fitur lain.
final courseByIdProvider = Provider((ref) {
  final list = ref.watch(coursesControllerProvider).value ?? const [];
  return {for (final c in list) c.id: c};
});