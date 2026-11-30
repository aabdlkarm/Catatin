import 'package:catatin_app/core/ui/app_button.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/flashcards/ui/flashcard_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_flashcard_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeFlashcardRepository fake;
  setUp(() => fake = FakeFlashcardRepository());

  Future<void> pump(WidgetTester t) async {
    await pumpApp(
      t,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FlashcardFormScreen())),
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

  testWidgets('belakang kosong → Wajib diisi', (t) async {
    await pump(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Depan *'), 'Apa itu limit?');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(fake.added, isEmpty);
  });

  testWidgets('valid → tersimpan dan ditutup', (t) async {
    await pump(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Depan *'), 'Apa itu limit?');
    await t.enterText(find.widgetWithText(TextFormField, 'Belakang *'), 'Nilai yang didekati');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.added.single.front, 'Apa itu limit?');
    expect(fake.added.single.back, 'Nilai yang didekati');
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('depan > 500 karakter ditolak', (t) async {
    await pump(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Depan *'), 'a' * 501);
    await t.enterText(find.widgetWithText(TextFormField, 'Belakang *'), 'b');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Maksimal 500 karakter'), findsOneWidget);
  });

  testWidgets('memakai top bar baru dan tombol Simpan menempel', (t) async {
    await pump(t);
    expect(find.text('Kartu Baru'), findsOneWidget);
    expect(find.byTooltip('Kembali'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Simpan'), findsOneWidget);
  });
}
