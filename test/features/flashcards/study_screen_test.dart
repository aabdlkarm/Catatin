import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/ui/study_screen.dart';
import 'package:catatin_app/features/progress/domain/study_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_flashcard_repository.dart';
import '../../fakes/fake_study_session_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  final cards = [
    card('f1', 'Depan 1', 'Belakang 1', courseId: 'c1'),
    card('f2', 'Depan 2', 'Belakang 2', courseId: 'c1'),
    card('f3', 'Depan 3', 'Belakang 3', courseId: 'c1'),
    card('f4', 'Lain', 'Lain B', courseId: 'c2'),
  ];

  Future<void> pump(WidgetTester t, {String? courseId}) async {
    await pumpApp(
      t,
      StudyScreen(courseId: courseId),
      overrides: [flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository(cards))],
    );
    await t.pumpAndSettle();
  }

  testWidgets('awal sisi depan kartu 1 dan penanda 1 / 3', (t) async {
    await pump(t, courseId: 'c1');
    expect(find.text('Depan 1'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
  });

  testWidgets('tanpa filter memuat semua kartu', (t) async {
    await pump(t);
    expect(find.text('1 / 4'), findsOneWidget);
  });

  testWidgets('tap membalik ke belakang lalu kembali', (t) async {
    await pump(t, courseId: 'c1');
    await t.tap(find.text('Depan 1'));
    await t.pumpAndSettle();
    expect(find.text('Belakang 1'), findsOneWidget);
    expect(find.text('BELAKANG'), findsOneWidget);
    await t.tap(find.text('Belakang 1'));
    await t.pumpAndSettle();
    expect(find.text('Depan 1'), findsOneWidget);
  });

  testWidgets('animasi flip berpindah sisi di pertengahan durasi', (t) async {
    await pump(t, courseId: 'c1');
    await t.tap(find.text('Depan 1'));
    // Mulai frame animasi flip
    await t.pump();
    // 100ms dari 380ms (sebelum titik tengah 190ms), masih sisi depan
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('DEPAN'), findsOneWidget);
    // Total 250ms (melewati titik tengah 190ms), sudah berganti ke sisi belakang
    await t.pump(const Duration(milliseconds: 150));
    expect(find.text('BELAKANG'), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.text('Belakang 1'), findsOneWidget);
  });

  testWidgets('geser ke kartu berikutnya, sisi kembali ke depan', (t) async {
    await pump(t, courseId: 'c1');
    await t.tap(find.text('Depan 1'));
    await t.pumpAndSettle();
    await t.fling(find.byType(PageView), const Offset(-600, 0), 1500);
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('Depan 2'), findsOneWidget);
  });

  testWidgets('tidak ada kartu', (t) async {
    await pump(t, courseId: 'zzz');
    expect(find.text('Belum ada kartu.'), findsOneWidget);
  });

  testWidgets('tombol Balik dan Kartu berikutnya', (t) async {
    await pump(t, courseId: 'c1');
    await t.tap(find.byTooltip('Balik'));
    await t.pumpAndSettle();
    expect(find.text('BELAKANG'), findsOneWidget);
    await t.tap(find.byTooltip('Kartu berikutnya'));
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('DEPAN'), findsOneWidget);
    expect(
      t.widget<LinearProgressIndicator>(find.byKey(const ValueKey('study-progress'))).value,
      closeTo(2 / 3, 0.001),
    );
  });

  testWidgets('Kartu sebelumnya nonaktif di kartu pertama, berikutnya nonaktif di terakhir', (t) async {
    await pump(t, courseId: 'c1');
    await t.tap(find.byTooltip('Kartu sebelumnya'));
    await t.pumpAndSettle();
    expect(find.text('1 / 3'), findsOneWidget);
    for (var k = 0; k < 3; k++) {
      await t.tap(find.byTooltip('Kartu berikutnya'));
      await t.pumpAndSettle();
    }
    expect(find.text('3 / 3'), findsOneWidget);
    await t.tap(find.byTooltip('Kartu sebelumnya'));
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('belakang 1000 karakter di-scroll tanpa overflow', (t) async {
    await pumpApp(
      t,
      const StudyScreen(),
      overrides: [
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository([card('f1', 'Depan', 'a ' * 500)])),
      ],
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Depan'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Ketuk untuk membalik'), findsOneWidget);
  });

  testWidgets('keluar dari mode belajar mencatat sesi (kartu dibuka & dibalik)', (t) async {
    final sessions = FakeStudySessionRepository();
    await pumpApp(
      t,
      const StudyScreen(courseId: 'c1'),
      overrides: [
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository(cards)),
        studySessionRepositoryProvider.overrideWithValue(sessions),
      ],
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Depan 1')); // balik kartu 1
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Kartu berikutnya'));
    await t.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);

    await t.pumpWidget(const SizedBox()); // layar ditutup
    await t.pump();
    final s = sessions.items.single;
    expect((s.courseId, s.cardsSeen, s.cardsFlipped), ('c1', 2, 1));
  });
}
