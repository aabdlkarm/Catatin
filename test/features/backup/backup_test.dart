import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/features/backup/data/backup_service.dart';
import 'package:catatin_app/features/backup/domain/backup.dart';
import 'package:catatin_app/features/backup/ui/backup_actions.dart';
import 'package:catatin_app/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

Uint8List bytesOf(Object json) => Uint8List.fromList(utf8.encode(jsonEncode(json)));

void main() {
  late Directory dir;
  late LocalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('catatin_backup_');
    store = LocalStore(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  final taskRow = {
    'id': 't1',
    'title': 'Kuis',
    'is_done': false,
    'created_at': '2026-11-01T00:00:00.000Z',
    'course_id': 'c1',
  };
  final courseRow = {
    'id': 'c1',
    'name': 'Kalkulus',
    'day_of_week': 1,
    'start_minute': 480,
    'end_minute': 580,
    'color': -12627531,
  };

  test('nama file cadangan', () {
    expect(BackupActions.fileName(DateTime(2026, 12, 6, 15, 30)), 'catatin-backup-20261206-1530.json');
  });

  test('kumpulkan → encode → decode → pulihkan ke perangkat lain', () async {
    await store.writeList('tasks', [taskRow]);
    await store.writeList('courses', [courseRow]);
    await store.writeList('notes', [
      {'id': 'n1', 'title': 'Catatan', 'content': 'isi', 'updated_at': '2026-11-02T00:00:00.000Z'},
    ]);
    await store.filesDir.create(recursive: true);
    final avatar = File('${store.filesDir.path}/avatar_1.jpg')..writeAsBytesSync([1, 2, 3]);
    await store.writeMap('profile', {'full_name': 'Budi', 'avatar_path': avatar.path});
    await store.writeMap('settings', const AppSettings(language: AppLanguage.en).toJson());

    final data = await BackupService(store, clock: () => DateTime(2026, 12, 6)).collect();
    final bytes = data.encode();
    final json = jsonDecode(utf8.decode(bytes)) as Map;
    expect(json['format'], backupFormat);
    expect(json['version'], backupVersion);

    final decoded = BackupData.decode(bytes);
    expect(decoded.rows('tasks').single['title'], 'Kuis');
    expect(decoded.profileName, 'Budi');
    expect(decoded.avatar, [1, 2, 3]);
    expect(decoded.settings!.language, AppLanguage.en);

    // "HP baru": folder lain dengan data berbeda yang akan diganti.
    final dir2 = Directory.systemTemp.createTempSync('catatin_backup_new_');
    addTearDown(() => dir2.deleteSync(recursive: true));
    final store2 = LocalStore(dir2);
    await store2.writeList('tasks', [
      {...taskRow, 'id': 'lama', 'title': 'Lama'},
    ]);
    await BackupService(store2, clock: () => DateTime(2026, 12, 7)).restore(decoded);

    expect((await store2.readList('tasks')).single['title'], 'Kuis');
    expect((await store2.readList('courses')).single['name'], 'Kalkulus');
    expect(await store2.readList('flashcards'), isEmpty);
    final profile = (await store2.readMap('profile'))!;
    expect(profile['full_name'], 'Budi');
    final newAvatar = profile['avatar_path'] as String;
    expect(newAvatar, startsWith(dir2.path));
    expect(File(newAvatar).readAsBytesSync(), [1, 2, 3]);
  });

  group('file tidak valid ditolak', () {
    void rejects(Object json, BackupError e) =>
        expect(() => BackupData.decode(bytesOf(json)), throwsA(isA<BackupException>().having((x) => x.error, 'error', e)));

    test('bukan JSON', () {
      expect(
        () => BackupData.decode(Uint8List.fromList(utf8.encode('{bukan json'))),
        throwsA(isA<BackupException>().having((x) => x.error, 'error', BackupError.invalid)),
      );
    });
    test('format lain', () => rejects({'format': 'lain', 'version': 1, 'data': {}}, BackupError.invalid));
    test('versi lebih baru', () => rejects({'format': backupFormat, 'version': 99, 'data': {}}, BackupError.tooNew));
    test('baris rusak', () {
      rejects({
        'format': backupFormat,
        'version': 1,
        'data': {
          'tasks': [
            {'id': 't1'},
          ],
        },
      }, BackupError.invalid);
    });
    test('id ganda', () {
      rejects({
        'format': backupFormat,
        'version': 1,
        'data': {
          'tasks': [taskRow, taskRow],
        },
      }, BackupError.invalid);
    });
    test('koleksi hilang dianggap kosong', () {
      final d = BackupData.decode(bytesOf({'format': backupFormat, 'version': 1, 'data': <String, Object>{}}));
      expect(d.rows('tasks'), isEmpty);
      expect(d.settings, isNull);
    });
  });
}
