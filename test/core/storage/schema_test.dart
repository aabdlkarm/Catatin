import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/core/storage/schema.dart';
import 'package:catatin_app/features/backup/domain/backup.dart';
import 'package:catatin_app/features/flashcards/data/local_flashcard_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late LocalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('catatin_schema_');
    store = LocalStore(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  final v1Card = {'id': 'f1', 'front': 'Q', 'back': 'A', 'created_at': '2026-11-01T00:00:00.000Z'};

  test('pemasangan baru: hanya penanda versi yang ditulis', () async {
    await migrateStore(store);
    expect(await storedSchemaVersion(store), schemaVersion);
    expect(File('${dir.path}/flashcards.json').existsSync(), isFalse);
  });

  test('data v1 (tanpa penanda) diberi kolom jadwal, nilai lama tidak ditimpa', () async {
    await store.writeList('flashcards', [
      v1Card,
      {...v1Card, 'id': 'f2', 'reps': 4, 'ease': 2.1},
    ]);
    await store.writeList('tasks', [
      {'id': 't1', 'title': 'Kuis', 'created_at': '2026-11-01T00:00:00.000Z'},
    ]);

    await migrateStore(store);

    final rows = await store.readList('flashcards');
    expect(rows[0], {
      ...v1Card,
      'due_at': null,
      'interval_days': 0,
      'ease': 2.5,
      'reps': 0,
      'lapses': 0,
      'reviewed_at': null,
    });
    expect((rows[1]['reps'], rows[1]['ease']), (4, 2.1));
    // Koleksi yang tidak dimigrasi tidak disentuh.
    expect((await store.readList('tasks')).single.keys, ['id', 'title', 'created_at']);
    expect(await storedSchemaVersion(store), schemaVersion);

    final cards = await LocalFlashcardRepository(store).fetchAll();
    expect(cards.every((c) => c.schedule.isNew), isTrue);
  });

  test('migrasi idempoten: dijalankan ulang hasilnya sama', () {
    final once = migrateCollections({
      'flashcards': [v1Card],
    }, 1);
    final twice = migrateCollections(once, 1);
    expect(jsonEncode(twice), jsonEncode(once));
  });

  test('sudah versi terbaru: tidak ada yang ditulis ulang', () async {
    await store.writeMap(metaCollection, {'schema_version': schemaVersion});
    await store.writeList('flashcards', [v1Card]);
    await migrateStore(store);
    expect((await store.readList('flashcards')).single, v1Card);
  });

  test('data dari versi aplikasi yang lebih baru dibiarkan', () async {
    await store.writeMap(metaCollection, {'schema_version': schemaVersion + 1});
    await store.writeList('flashcards', [v1Card]);
    await migrateStore(store);
    expect((await store.readList('flashcards')).single, v1Card);
    expect(await storedSchemaVersion(store), schemaVersion + 1);
  });

  test('cadangan versi 1 dimigrasikan saat diimpor', () {
    final bytes = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'format': backupFormat,
          'version': 1,
          'data': {
            'flashcards': [v1Card],
          },
        }),
      ),
    );
    final d = BackupData.decode(bytes);
    final row = d.rows('flashcards').single;
    expect((row['interval_days'], row['ease'], row['due_at']), (0, 2.5, null));
  });

  test('cadangan baru ditulis dengan versi skema saat ini', () {
    expect(backupVersion, schemaVersion);
  });
}
