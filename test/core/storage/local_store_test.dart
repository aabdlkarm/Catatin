import 'dart:io';

import 'package:catatin_app/core/storage/local_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late LocalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('catatin_store_');
    store = LocalStore(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('koleksi yang belum ada dibaca sebagai daftar kosong', () async {
    expect(await store.readList('tasks'), isEmpty);
    expect(await store.readMap('profile'), isNull);
  });

  test('tulis lalu baca kembali, juga dari instance baru (persisten)', () async {
    await store.writeList('tasks', [
      {'id': 'a', 'title': 'Kuis'},
    ]);
    await store.writeMap('profile', {'full_name': 'Budi'});
    final reopened = LocalStore(dir);
    expect(await reopened.readList('tasks'), [
      {'id': 'a', 'title': 'Kuis'},
    ]);
    expect(await reopened.readMap('profile'), {'full_name': 'Budi'});
  });

  test('update paralel tidak saling menimpa', () async {
    await Future.wait([
      for (var i = 0; i < 20; i++)
        store.updateList(
          'tasks',
          (rows) => [
            ...rows,
            {'id': '$i'},
          ],
        ),
    ]);
    expect((await store.readList('tasks')).length, 20);
  });

  test('tidak meninggalkan file sementara', () async {
    await store.writeList('tasks', [
      {'id': 'a'},
    ]);
    expect(dir.listSync().map((e) => e.uri.pathSegments.last), ['tasks.json']);
  });

  test('newId unik', () {
    final ids = {for (var i = 0; i < 1000; i++) newId()};
    expect(ids.length, 1000);
  });
}
