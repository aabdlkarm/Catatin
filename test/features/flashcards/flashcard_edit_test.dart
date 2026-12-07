import 'dart:io';

import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/flashcards/data/local_flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/domain/srs.dart';
import 'package:catatin_app/features/flashcards/ui/flashcard_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_flashcard_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('LocalFlashcardRepository', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('catatin_card_edit_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('kartu baru tersimpan dengan jadwal awal', () async {
      final repo = LocalFlashcardRepository(LocalStore(dir));
      await repo.add(const FlashcardDraft(front: 'Q', back: 'A'));
      final c = (await repo.fetchAll()).single;
      expect(c.schedule.isNew, isTrue);
      expect(c.reviewedAt, isNull);
    });

    test('simpan nilai lalu ubah isi: jadwal tetap', () async {
      final repo = LocalFlashcardRepository(LocalStore(dir));
      await repo.add(const FlashcardDraft(front: 'Q', back: 'A'));
      final id = (await repo.fetchAll()).single.id;
      final now = DateTime(2026, 12, 7, 9);
      final next = const CardSchedule().review(ReviewGrade.good, now);

      await repo.saveReview(id, next, now);
      await repo.update(id, const FlashcardDraft(front: ' Q baru ', back: 'A baru', courseId: 'c1'));

      final c = (await repo.fetchAll()).single;
      expect((c.front, c.back, c.courseId), ('Q baru', 'A baru', 'c1'));
      expect((c.schedule.dueAt, c.schedule.intervalDays, c.schedule.reps), (DateTime(2026, 12, 8), 1, 1));
      expect(c.reviewedAt, now);
    });
  });

  group('form ubah kartu', () {
    late FakeFlashcardRepository fake;
    setUp(() => fake = FakeFlashcardRepository([card('f1', 'Apa itu limit?', 'Nilai pendekatan', courseId: 'c1')]));

    Future<void> pump(WidgetTester t, String id) async {
      await pumpApp(
        t,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => FlashcardFormScreen(cardId: id))),
              child: const Text('buka'),
            ),
          ),
        ),
        overrides: [
          flashcardRepositoryProvider.overrideWithValue(fake),
          courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        ],
      );
      await t.tap(find.text('buka'));
      await t.pumpAndSettle();
    }

    testWidgets('terisi data lama, simpan memanggil update', (t) async {
      await pump(t, 'f1');
      expect(find.text('Ubah Kartu'), findsOneWidget);
      await t.enterText(find.widgetWithText(TextFormField, 'Nilai pendekatan'), 'Nilai yang didekati');
      await t.tap(find.text('Simpan'));
      await t.pumpAndSettle();
      final (id, d) = fake.updated.single;
      expect((id, d.front, d.back, d.courseId), ('f1', 'Apa itu limit?', 'Nilai yang didekati', 'c1'));
      expect(fake.added, isEmpty);
      expect(find.text('buka'), findsOneWidget);
    });

    testWidgets('hapus dari form dengan konfirmasi', (t) async {
      await pump(t, 'f1');
      await t.tap(find.byTooltip('Hapus'));
      await t.pumpAndSettle();
      expect(find.text('Hapus 1 kartu?'), findsOneWidget);
      await t.tap(find.text('Hapus').last);
      await t.pumpAndSettle();
      expect(fake.deleted, ['f1']);
    });

    testWidgets('kartu yang sudah tidak ada', (t) async {
      await pump(t, 'zzz');
      expect(find.text('Kartu tidak ditemukan. Mungkin sudah dihapus.'), findsOneWidget);
    });
  });
}
