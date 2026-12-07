import '../../../core/storage/local_store.dart';
import '../domain/flashcard.dart';
import '../domain/flashcard_repository.dart';
import '../domain/srs.dart';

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
      {
        ...d.toJson(),
        ...const CardSchedule().toJson(),
        'reviewed_at': null,
        'id': newId(),
        'created_at': clock().toUtc().toIso8601String(),
      },
    ],
  );

  @override
  Future<void> update(String id, FlashcardDraft d) => _store.updateList(
    _name,
    (rows) => [
      for (final r in rows) r['id'] == id ? {...r, ...d.toJson()} : r,
    ],
  );

  @override
  Future<void> saveReview(String id, CardSchedule s, DateTime reviewedAt) => _store.updateList(
    _name,
    (rows) => [
      for (final r in rows)
        r['id'] == id ? {...r, ...s.toJson(), 'reviewed_at': reviewedAt.toUtc().toIso8601String()} : r,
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
