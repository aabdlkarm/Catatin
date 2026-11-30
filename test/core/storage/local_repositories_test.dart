import 'dart:io';
import 'dart:typed_data';

import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/features/auth/data/local_auth_repository.dart';
import 'package:catatin_app/features/courses/data/local_course_repository.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/flashcards/data/local_flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:catatin_app/features/notes/data/local_note_repository.dart';
import 'package:catatin_app/features/notes/domain/note.dart';
import 'package:catatin_app/features/profile/data/local_profile_repository.dart';
import 'package:catatin_app/features/tasks/data/local_task_repository.dart';
import 'package:catatin_app/features/tasks/domain/task.dart';
import 'package:flutter_test/flutter_test.dart';

CourseDraft courseDraft(String name, int day, int start, {int color = 0xFF6C52E7}) =>
    CourseDraft(name: name, dayOfWeek: day, startMinute: start, endMinute: start + 60, color: color);

void main() {
  late Directory dir;
  late LocalStore store;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('catatin_repo_');
    store = LocalStore(dir);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  group('matkul', () {
    test('urut hari lalu jam mulai; ubah; warna lama tetap utuh', () async {
      final repo = LocalCourseRepository(store);
      await repo.add(courseDraft('Rabu', 3, 480));
      await repo.add(courseDraft('Senin siang', 1, 780, color: 0xFFFF9800));
      await repo.add(courseDraft('Senin pagi', 1, 480));
      var all = await repo.fetchAll();
      expect(all.map((c) => c.name), ['Senin pagi', 'Senin siang', 'Rabu']);
      expect(all[1].color, 0xFFFF9800);

      await repo.update(all[0].id, courseDraft('Kalkulus', 1, 480));
      all = await repo.fetchAll();
      expect(all.first.name, 'Kalkulus');
      expect(all.length, 3);
    });

    test('hapus matkul mengosongkan course_id di tugas, kartu, dan catatan', () async {
      final courses = LocalCourseRepository(store);
      await courses.add(courseDraft('Kalkulus', 1, 480));
      final id = (await courses.fetchAll()).single.id;
      final tasks = LocalTaskRepository(store);
      final cards = LocalFlashcardRepository(store);
      final notes = LocalNoteRepository(store);
      await tasks.add(TaskDraft(title: 'Kuis', courseId: id));
      await cards.add(FlashcardDraft(front: 'Limit', back: 'x', courseId: id));
      await notes.add(NoteDraft(title: 'Rangkuman', content: '', courseId: id));

      await courses.delete(id);

      expect(await courses.fetchAll(), isEmpty);
      expect((await tasks.fetchAll()).single.courseId, isNull);
      expect((await cards.fetchAll()).single.courseId, isNull);
      expect((await notes.fetchAll()).single.courseId, isNull);
    });
  });

  group('tugas', () {
    test('terbaru dulu, tandai selesai, hapus lalu urungkan', () async {
      final repo = LocalTaskRepository(store, clock: _Clock().call);
      await repo.add(const TaskDraft(title: '  Lama  '));
      await repo.add(TaskDraft(title: 'Baru', description: 'isi', dueAt: DateTime(2026, 11, 24, 13)));
      var all = await repo.fetchAll();
      expect(all.map((t) => t.title), ['Baru', 'Lama']);
      expect(all.first.dueAt, DateTime(2026, 11, 24, 13));
      expect(all.first.isDone, isFalse);

      await repo.setDone(all.first.id, true);
      expect((await repo.fetchAll()).first.isDone, isTrue);

      final removed = (await repo.fetchAll()).first;
      await repo.delete(removed.id);
      expect((await repo.fetchAll()).map((t) => t.title), ['Lama']);
      await repo.restore(removed);
      all = await repo.fetchAll();
      expect(all.map((t) => t.id), [removed.id, isNot(removed.id)]);
      expect(all.first.isDone, isTrue);
    });
  });

  group('flashcard', () {
    test('terbaru dulu, teks di-trim, hapus', () async {
      final repo = LocalFlashcardRepository(store, clock: _Clock().call);
      await repo.add(const FlashcardDraft(front: ' A ', back: ' a '));
      await repo.add(const FlashcardDraft(front: 'B', back: 'b'));
      final all = await repo.fetchAll();
      expect(all.map((f) => f.front), ['B', 'A']);
      expect(all.last.back, 'a');
      await repo.delete(all.first.id);
      expect((await repo.fetchAll()).map((f) => f.front), ['A']);
    });
  });

  group('catatan', () {
    test('urut terakhir diubah; update menyentuh updated_at', () async {
      final clock = _Clock();
      final repo = LocalNoteRepository(store, clock: clock.call);
      await repo.add(const NoteDraft(title: 'Satu', content: ''));
      await repo.add(const NoteDraft(title: 'Dua', content: ''));
      var all = await repo.fetchAll();
      expect(all.map((n) => n.title), ['Dua', 'Satu']);

      await repo.update(all.last.id, const NoteDraft(title: 'Satu diubah', content: 'isi'));
      all = await repo.fetchAll();
      expect(all.map((n) => n.title), ['Satu diubah', 'Dua']);
      expect(all.first.content, 'isi');
      expect(all.first.updatedAt.isAfter(all.last.updatedAt), isTrue);

      await repo.delete(all.first.id);
      expect((await repo.fetchAll()).map((n) => n.title), ['Dua']);
    });
  });

  group('profil', () {
    test('default lokal, ubah nama ter-trim, persisten', () async {
      final repo = LocalProfileRepository(store);
      var p = await repo.fetch();
      expect(p.fullName, 'Pengguna Catatin');
      expect(p.email, localEmail);
      expect(p.avatarPath, isNull);
      await repo.updateName('  Budi  ');
      p = await LocalProfileRepository(LocalStore(dir)).fetch();
      expect(p.fullName, 'Budi');
    });

    test('foto disimpan sebagai file; ganti foto menghapus file lama', () async {
      final repo = LocalProfileRepository(store, clock: _Clock().call);
      await repo.uploadAvatar(Uint8List.fromList([1, 2, 3]));
      final first = (await repo.fetch()).avatarPath!;
      expect(File(first).readAsBytesSync(), [1, 2, 3]);

      await repo.uploadAvatar(Uint8List.fromList([4, 5]));
      final second = (await repo.fetch()).avatarPath!;
      expect(second, isNot(first));
      expect(File(second).readAsBytesSync(), [4, 5]);
      expect(File(first).existsSync(), isFalse);
    });
  });

  group('login lokal', () {
    test('awal belum masuk; masuk dan keluar tersimpan antar sesi', () async {
      var auth = await LocalAuthRepository.open(store);
      expect(auth.currentUser, isNull);
      final events = <String?>[];
      final sub = auth.authStateChanges().listen((u) => events.add(u?.id));

      await auth.signIn();
      expect(auth.currentUser, localUser);
      auth = await LocalAuthRepository.open(LocalStore(dir));
      expect(auth.currentUser, localUser);

      await auth.signOut();
      expect(auth.currentUser, isNull);
      expect((await LocalAuthRepository.open(LocalStore(dir))).currentUser, isNull);

      await Future<void>.delayed(Duration.zero);
      expect(events, [null, localUser.id]);
      await sub.cancel();
    });
  });
}

/// Jam palsu yang maju 1 detik setiap dipanggil.
class _Clock {
  var _t = DateTime(2026, 11, 23, 10);
  DateTime call() => _t = _t.add(const Duration(seconds: 1));
}
