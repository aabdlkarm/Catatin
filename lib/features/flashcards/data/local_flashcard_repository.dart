import '../../../core/storage/local_store.dart';
import '../domain/flashcard.dart';
import '../domain/flashcard_repository.dart';

class LocalFlashcardRepository implements FlashcardRepository {
  LocalFlashcardRepository(this._store, {this.clock = DateTime.now});

  final LocalStore _store;
  final DateTime Function() clock;

  static const _name = 'flashcards';

  @override
  Future<List<Flashcard>> fetchAll() async =>
      (await _store.readList(_name)).map(Flashcard.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> add(FlashcardDraft d) => _store.updateList(
    _name,
    (rows) => [
      ...rows,
      {...d.toJson(), 'id': newId(), 'created_at': clock().toUtc().toIso8601String()},
    ],
  );

  @override
  Future<void> delete(String id) => _store.updateList(_name, (rows) => rows.where((r) => r['id'] != id).toList());

  @override
  Future<void> deleteMany(Set<String> ids) async {
    if (ids.isEmpty) return;
    await _store.updateList(_name, (rows) => rows.where((r) => !ids.contains(r['id'])).toList());
  }
}