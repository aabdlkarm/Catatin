import '../../../core/storage/local_store.dart';
import '../domain/course.dart';
import '../domain/course_repository.dart';

class LocalCourseRepository implements CourseRepository {
  LocalCourseRepository(this._store, {this.clock = DateTime.now});

  final LocalStore _store;
  final DateTime Function() clock;

  static const _name = 'courses';

  /// Koleksi yang merujuk matkul; rujukannya dikosongkan saat matkul dihapus.
  static const _referencing = ['tasks', 'flashcards', 'notes'];

  @override
  Future<List<Course>> fetchAll() async {
    final all = (await _store.readList(_name)).map(Course.fromJson).toList();
    return all..sort((a, b) {
      final byDay = a.dayOfWeek.compareTo(b.dayOfWeek);
      return byDay != 0 ? byDay : a.startMinute.compareTo(b.startMinute);
    });
  }

  @override
  Future<void> add(CourseDraft d) => _store.updateList(
    _name,
    (rows) => [
      ...rows,
      {...d.toJson(), 'id': newId(), 'created_at': clock().toUtc().toIso8601String()},
    ],
  );

  @override
  Future<void> update(String id, CourseDraft d) => _store.updateList(
    _name,
    (rows) => [
      for (final r in rows) r['id'] == id ? {...r, ...d.toJson()} : r,
    ],
  );

  @override
  Future<void> delete(String id) async {
    await _store.updateList(_name, (rows) => rows.where((r) => r['id'] != id).toList());
    for (final c in _referencing) {
      await _store.updateList(
        c,
        (rows) => [
          for (final r in rows) r['course_id'] == id ? {...r, 'course_id': null} : r,
        ],
      );
    }
  }
}
