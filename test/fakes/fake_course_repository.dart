import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';

class FakeCourseRepository implements CourseRepository {
  FakeCourseRepository([List<Course>? initial]) : items = [...?initial];

  final List<Course> items;
  final added = <CourseDraft>[];
  final updated = <(String, CourseDraft)>[];
  final deleted = <String>[];
  int fetchCalls = 0;
  bool failFetch = false;
  bool failWrite = false;

  @override
  Future<List<Course>> fetchAll() async {
    fetchCalls++;
    if (failFetch) throw Exception('fetch gagal');
    final l = [...items]
      ..sort((a, b) => a.dayOfWeek != b.dayOfWeek ? a.dayOfWeek - b.dayOfWeek : a.startMinute - b.startMinute);
    return l;
  }

  @override
  Future<void> add(CourseDraft d) async {
    if (failWrite) throw Exception('write gagal');
    added.add(d);
    items.add(
      Course(
        id: 'c${items.length + 1}',
        name: d.name.trim(),
        lecturer: d.lecturer,
        room: d.room,
        dayOfWeek: d.dayOfWeek,
        startMinute: d.startMinute,
        endMinute: d.endMinute,
        color: d.color,
      ),
    );
  }

  @override
  Future<void> update(String id, CourseDraft d) async {
    if (failWrite) throw Exception('write gagal');
    updated.add((id, d));
  }

  @override
  Future<void> delete(String id) async {
    if (failWrite) throw Exception('write gagal');
    deleted.add(id);
    items.removeWhere((c) => c.id == id);
  }
}

const kalkulus = Course(
  id: 'c1',
  name: 'Kalkulus',
  lecturer: 'Dr. Siti',
  room: 'A1.203',
  dayOfWeek: 1,
  startMinute: 480,
  endMinute: 580,
  color: 0xFF3F51B5,
);
