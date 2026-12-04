import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/ui/flashcards_controller.dart';
import 'package:catatin_app/features/flashcards/ui/flashcards_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_flashcard_repository.dart';
import '../../helpers/pump_app.dart';

const fisika = Course(id: 'c2', name: 'Fisika', dayOfWeek: 2, startMinute: 480, endMinute: 600, color: 0xFF009688);

void main() {
  Future<FakeFlashcardRepository> pump(WidgetTester t, List<dynamic> cards) async {
    final fake = FakeFlashcardRepository(cards.cast());
    await pumpApp(
      t,
      const FlashcardsScreen(),
      overrides: [
        flashcardRepositoryProvider.overrideWithValue(fake),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus, fisika])),
      ],
    );
    await t.pumpAndSettle();
    return fake;
  }

  testWidgets('kosong → pesan dan tombol Belajar tidak ada', (t) async {
    await pump(t, []);
    expect(find.text('Belum ada kartu.'), findsOneWidget);
    expect(find.byTooltip('Belajar'), findsNothing);
  });

  testWidgets('menampilkan depan kartu dan nama matkul', (t) async {
    await pump(t, [card('f1', 'Apa itu limit?', 'x', courseId: 'c1')]);
    expect(find.text('Apa itu limit?'), findsOneWidget);
    expect(find.text('Kalkulus'), findsWidgets);
    expect(find.byTooltip('Belajar'), findsOneWidget);
  });

  testWidgets('filter matkul', (t) async {
    await pump(t, [card('f1', 'Limit', 'x', courseId: 'c1'), card('f2', 'Gaya', 'y', courseId: 'c2')]);
    await t.tap(find.widgetWithText(ChoiceChip, 'Kalkulus'));
    await t.pumpAndSettle();
    expect(find.text('Limit'), findsOneWidget);
    expect(find.text('Gaya'), findsNothing);
    await t.tap(find.widgetWithText(ChoiceChip, 'Semua'));
    await t.pumpAndSettle();
    expect(find.text('Gaya'), findsOneWidget);
  });

  testWidgets('long-press masuk mode pilih dan hapus banyak kartu sekaligus', (t) async {
    final fake = await pump(t, [
      card('f1', 'Limit', 'x'),
      card('f2', 'Gaya', 'y'),
      card('f3', 'Usaha', 'z'),
    ]);
    await t.longPress(find.text('Limit'));
    await t.pumpAndSettle();
    expect(find.text('1 dipilih'), findsOneWidget);
    expect(find.text('Pilih semua'), findsOneWidget);

    await t.tap(find.text('Gaya'));
    await t.pumpAndSettle();
    expect(find.text('2 dipilih'), findsOneWidget);

    await t.tap(find.text('Hapus'));
    await t.pumpAndSettle();
    expect(find.text('Hapus 2 kartu?'), findsOneWidget);

    await t.tap(find.text('Hapus').last);
    await t.pumpAndSettle();
    expect(fake.deleted, ['f1', 'f2']);
    expect(find.text('Limit'), findsNothing);
    expect(find.text('Gaya'), findsNothing);
    expect(find.text('Usaha'), findsOneWidget);
  });

  testWidgets('tombol Pilih, Pilih semua, dan Batal pilih', (t) async {
    await pump(t, [card('f1', 'Limit', 'x'), card('f2', 'Gaya', 'y')]);
    await t.tap(find.text('Pilih'));
    await t.pumpAndSettle();
    expect(find.text('0 dipilih'), findsOneWidget);

    await t.tap(find.text('Pilih semua'));
    await t.pumpAndSettle();
    expect(find.text('2 dipilih'), findsOneWidget);
    expect(find.text('Batal semua'), findsOneWidget);

    await t.tap(find.byTooltip('Batal pilih'));
    await t.pumpAndSettle();
    expect(find.text('2 dipilih'), findsNothing);
    expect(find.text('Pilih'), findsOneWidget);
  });

  testWidgets('filter ke matkul yang sudah terhapus diabaikan', (t) async {
    await pumpApp(
      t,
      const FlashcardsScreen(),
      overrides: [
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository([card('f1', 'Limit', 'x')])),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        flashcardFilterProvider.overrideWith(_StaleFilter.new),
      ],
    );
    await t.pumpAndSettle();
    expect(find.text('Limit'), findsOneWidget);
    expect(t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Semua')).selected, isTrue);
  });

  testWidgets('hero belajar menghitung kartu sesuai filter', (t) async {
    await pump(t, [
      card('f1', 'Limit', 'x', courseId: 'c1'),
      card('f2', 'Turunan', 'y', courseId: 'c1'),
      card('f3', 'Umum', 'z'),
    ]);
    expect(find.text('Belajar 3 kartu'), findsOneWidget);
    expect(find.text('Semua mata kuliah · ketuk untuk mulai'), findsOneWidget);
    await t.tap(find.widgetWithText(ChoiceChip, 'Kalkulus'));
    await t.pumpAndSettle();
    expect(find.text('Belajar 2 kartu'), findsOneWidget);
    expect(find.text('Kalkulus · ketuk untuk mulai'), findsOneWidget);
    expect(find.text('2 kartu'), findsOneWidget);
  });

  testWidgets('tap hero membuka mode belajar sesuai filter', (t) async {
    final router = GoRouter(
      initialLocation: '/flashcards',
      routes: [
        GoRoute(
          path: '/flashcards',
          builder: (_, _) => const FlashcardsScreen(),
          routes: [GoRoute(path: 'study', builder: (_, s) => Text('STUDY ${s.uri.queryParameters['course']}'))],
        ),
      ],
    );
    await t.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          flashcardRepositoryProvider.overrideWithValue(
            FakeFlashcardRepository([
              card('f1', 'Limit', 'x', courseId: 'c1'),
              card('f2', 'Gaya', 'y', courseId: 'c2'),
            ]),
          ),
          courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus, fisika])),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ChoiceChip, 'Kalkulus'));
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Belajar'));
    await t.pumpAndSettle();
    expect(find.text('STUDY c1'), findsOneWidget);
  });

  testWidgets('depan 500 karakter tanpa overflow', (t) async {
    final long = ('Jelaskan konsep limit fungsi ' * 20).substring(0, 500);
    await pump(t, [card('f1', long, 'x', courseId: 'c1')]);
    expect(t.takeException(), isNull);
    expect(t.widget<Text>(find.text(long)).maxLines, 3);
  });

  testWidgets('nama matkul sangat panjang di chip tanpa overflow', (t) async {
    final panjang = Course(
      id: 'c3',
      name: 'Matematika ' * 9,
      dayOfWeek: 3,
      startMinute: 480,
      endMinute: 600,
      color: 0xFFF0A92B,
    );
    await pumpApp(
      t,
      const FlashcardsScreen(),
      overrides: [
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository([card('f1', 'A', 'x', courseId: 'c3')])),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([panjang])),
      ],
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}

class _StaleFilter extends FlashcardFilter {
  @override
  String? build() => 'hilang';
}