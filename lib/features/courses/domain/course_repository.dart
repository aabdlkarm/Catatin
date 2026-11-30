import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_course_repository.dart';
import 'course.dart';

abstract class CourseRepository {
  /// Urut hari lalu jam mulai.
  Future<List<Course>> fetchAll();
  Future<void> add(CourseDraft d);
  Future<void> update(String id, CourseDraft d);
  Future<void> delete(String id);
}

final courseRepositoryProvider = Provider<CourseRepository>(
  (ref) => LocalCourseRepository(ref.watch(localStoreProvider)),
);
