import '../../courses/domain/course.dart';
import '../../flashcards/domain/flashcard.dart';
import '../../notes/domain/note.dart';
import '../../tasks/domain/task.dart';

/// Jenis data yang bisa dicari; null di filter = semua jenis.
enum SearchType { tasks, courses, cards, notes }

sealed class SearchHit {
  const SearchHit();

  /// Matkul terkait (untuk filter dan label).
  String? get courseId;
}

class TaskHit extends SearchHit {
  const TaskHit(this.task);
  final Task task;
  @override
  String? get courseId => task.courseId;
}

class CourseHit extends SearchHit {
  const CourseHit(this.course);
  final Course course;
  @override
  String? get courseId => course.id;
}

class CardHit extends SearchHit {
  const CardHit(this.card);
  final Flashcard card;
  @override
  String? get courseId => card.courseId;
}

class NoteHit extends SearchHit {
  const NoteHit(this.note);
  final Note note;
  @override
  String? get courseId => note.courseId;
}

class SearchResults {
  const SearchResults({this.tasks = const [], this.courses = const [], this.cards = const [], this.notes = const []});

  final List<TaskHit> tasks;
  final List<CourseHit> courses;
  final List<CardHit> cards;
  final List<NoteHit> notes;

  int get total => tasks.length + courses.length + cards.length + notes.length;
}

/// Normalisasi untuk pencocokan: huruf kecil, spasi dirapikan.
String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

/// Semua kata di [query] harus muncul di salah satu [fields] (tidak peka huruf besar).
bool matchesQuery(String query, Iterable<String?> fields) {
  final words = _norm(query).split(' ').where((w) => w.isNotEmpty);
  if (words.isEmpty) return true;
  final hay = _norm(fields.whereType<String>().join(' '));
  return words.every(hay.contains);
}

/// Cari di semua data. Query kosong tanpa filter apa pun mengembalikan hasil kosong
/// (layar menampilkan petunjuk); query kosong dengan filter menampilkan semua yang lolos filter.
SearchResults search({
  required String query,
  SearchType? type,
  String? courseId,
  required List<Task> tasks,
  required List<Course> courses,
  required List<Flashcard> cards,
  required List<Note> notes,
}) {
  if (query.trim().isEmpty && type == null && courseId == null) return const SearchResults();
  final names = {for (final c in courses) c.id: c.name};
  bool want(SearchType t) => type == null || type == t;
  bool inCourse(String? id) => courseId == null || id == courseId;

  return SearchResults(
    tasks: want(SearchType.tasks)
        ? [
            for (final t in tasks)
              if (inCourse(t.courseId) && matchesQuery(query, [t.title, t.description, names[t.courseId]])) TaskHit(t),
          ]
        : const [],
    courses: want(SearchType.courses)
        ? [
            for (final c in courses)
              if (inCourse(c.id) && matchesQuery(query, [c.name, c.lecturer, c.room])) CourseHit(c),
          ]
        : const [],
    cards: want(SearchType.cards)
        ? [
            for (final f in cards)
              if (inCourse(f.courseId) && matchesQuery(query, [f.front, f.back, names[f.courseId]])) CardHit(f),
          ]
        : const [],
    notes: want(SearchType.notes)
        ? [
            for (final n in notes)
              if (inCourse(n.courseId) && matchesQuery(query, [n.title, n.content, names[n.courseId]])) NoteHit(n),
          ]
        : const [],
  );
}
