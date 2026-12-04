import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';

class FakeFlashcardRepository implements FlashcardRepository {
  FakeFlashcardRepository([List<Flashcard>? initial]) : items = [...?initial];

  final List<Flashcard> items;
  final added = <FlashcardDraft>[];
  final deleted = <String>[];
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

Flashcard card(String id, String front, String back, {String? courseId}) =>
    Flashcard(id: id, front: front, back: back, courseId: courseId, createdAt: DateTime(2026, 11, 1));