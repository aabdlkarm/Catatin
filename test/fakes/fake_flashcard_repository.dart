import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/domain/srs.dart';

class FakeFlashcardRepository implements FlashcardRepository {
  FakeFlashcardRepository([List<Flashcard>? initial]) : items = [...?initial];

  final List<Flashcard> items;
  final added = <FlashcardDraft>[];
  final deleted = <String>[];
  final updated = <(String, FlashcardDraft)>[];
  final reviews = <(String, CardSchedule)>[];
  bool failFetch = false;
  bool failWrite = false;

  @override
  Future<List<Flashcard>> fetchAll() async {
    if (failFetch) throw Exception('fetch gagal');
    return [...items];
  }

  @override
  Future<void> add(FlashcardDraft d) async {
    if (failWrite) throw Exception('write gagal');
    added.add(d);
    items.insert(
      0,
      Flashcard(
        id: 'f${items.length + 1}',
        front: d.front.trim(),
        back: d.back.trim(),
        courseId: d.courseId,
        createdAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> update(String id, FlashcardDraft d) async {
    if (failWrite) throw Exception('write gagal');
    updated.add((id, d));
    final i = items.indexWhere((f) => f.id == id);
    if (i < 0) return;
    final old = items[i];
    items[i] = Flashcard(
      id: id,
      front: d.front.trim(),
      back: d.back.trim(),
      courseId: d.courseId,
      createdAt: old.createdAt,
      schedule: old.schedule,
      reviewedAt: old.reviewedAt,
    );
  }

  @override
  Future<void> saveReview(String id, CardSchedule s, DateTime reviewedAt) async {
    if (failWrite) throw Exception('write gagal');
    reviews.add((id, s));
    final i = items.indexWhere((f) => f.id == id);
    if (i >= 0) items[i] = items[i].withReview(s, reviewedAt);
  }

  @override
  Future<void> delete(String id) async {
    if (failWrite) throw Exception('write gagal');
    deleted.add(id);
    items.removeWhere((f) => f.id == id);
  }

  @override
  Future<void> deleteMany(Set<String> ids) async {
    if (failWrite) throw Exception('write gagal');
    if (ids.isEmpty) return;
    deleted.addAll(ids);
    items.removeWhere((f) => ids.contains(f.id));
  }
}

Flashcard card(String id, String front, String back, {String? courseId, CardSchedule schedule = const CardSchedule()}) =>
    Flashcard(id: id, front: front, back: back, courseId: courseId, createdAt: DateTime(2026, 11, 1), schedule: schedule);