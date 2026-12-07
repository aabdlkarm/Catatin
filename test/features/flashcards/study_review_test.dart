import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/domain/srs.dart';
import 'package:catatin_app/features/flashcards/ui/study_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_flashcard_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 12, 7, 9);

  Future<FakeFlashcardRepository> pump(WidgetTester t, List<Flashcard> cards) async {
    final fake = FakeFlashcardRepository(cards);
    await pumpApp(
      t,
      const StudyScreen(),
      overrides: [
        flashcardRepositoryProvider.overrideWithValue(fake),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await t.pumpAndSettle();
    return fake;
  }

  Future<void> flipAndGrade(WidgetTester t, ReviewGrade g) async {
    await t.tap(find.byTooltip('Balik'));
    await t.pumpAndSettle();
    await t.tap(find.byKey(ValueKey('grade-${g.name}')));
    await t.pumpAndSettle();
  }

  testWidgets('hanya kartu jatuh tempo, terlama dulu lalu kartu baru', (t) async {
    await pump(t, [
      card('baru', 'Baru', 'x'),
      card('nanti', 'Nanti', 'x', schedule: CardSchedule(dueAt: DateTime(2026, 12, 10), reps: 1, intervalDays: 3)),
      card('lama', 'Lama', 'x', schedule: CardSchedule(dueAt: DateTime(2026, 12, 1), reps: 1, intervalDays: 1)),
    ]);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Lama'), findsOneWidget);
  });

  testWidgets('tombol nilai muncul setelah dibalik dan menunjukkan jeda berikutnya', (t) async {
    await pump(t, [card('f1', 'Depan', 'Belakang')]);
    expect(find.byKey(const ValueKey('grade-good')), findsNothing);
    expect(find.text('Balik kartu, lalu nilai seberapa ingat kamu.'), findsOneWidget);
    await t.tap(find.byTooltip('Balik'));
    await t.pumpAndSettle();
    expect(find.text('Lupa'), findsOneWidget);
    expect(find.text('<10 mnt'), findsOneWidget);
    expect(find.text('Ingat'), findsOneWidget);
    expect(find.text('1 hari'), findsNWidgets(2)); // Ragu & Ingat untuk kartu baru
  });

  testWidgets('Ingat menyimpan jadwal dan pindah ke kartu berikutnya; kartu terakhir menutup sesi', (t) async {
    final fake = await pump(t, [card('f1', 'Satu', 'a'), card('f2', 'Dua', 'b')]);
    await flipAndGrade(t, ReviewGrade.good);
    expect(fake.reviews.single.$1, 'f1');
    expect(fake.reviews.single.$2.dueAt, DateTime(2026, 12, 8));
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Dua'), findsOneWidget);

    await flipAndGrade(t, ReviewGrade.hard);
    expect(find.text('Sesi selesai'), findsOneWidget);
    expect(find.text('Kerja bagus! 2 kartu sudah dinilai.'), findsOneWidget);
  });

  testWidgets('Lupa mengulang kartu di akhir sesi', (t) async {
    final fake = await pump(t, [card('f1', 'Satu', 'a')]);
    await flipAndGrade(t, ReviewGrade.again);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Satu'), findsOneWidget);
    expect(fake.reviews.single.$2.lapses, 1);

    await flipAndGrade(t, ReviewGrade.good);
    expect(find.text('Sesi selesai'), findsOneWidget);
    expect(find.text('Kerja bagus! 1 kartu sudah dinilai.'), findsOneWidget);
  });

  testWidgets('tidak ada yang jatuh tempo → bisa latihan semua tanpa mengubah jadwal', (t) async {
    final fake = await pump(t, [
      card('f1', 'Satu', 'a', schedule: CardSchedule(dueAt: DateTime(2026, 12, 9), reps: 1, intervalDays: 2)),
    ]);
    expect(find.text('Semua kartu sudah diulang'), findsOneWidget);
    expect(find.textContaining('Kartu berikutnya:'), findsOneWidget);

    await t.tap(find.text('Latihan semua kartu'));
    await t.pumpAndSettle();
    expect(find.text('1 / 1'), findsOneWidget);
    expect(find.text('Mode latihan: jadwal ulang tidak berubah.'), findsOneWidget);
    await t.tap(find.byTooltip('Balik'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('grade-good')), findsNothing);
    expect(fake.reviews, isEmpty);
  });
}
