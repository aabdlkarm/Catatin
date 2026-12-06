import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';
import 'package:catatin_app/features/notes/ui/note_card.dart';
import 'package:catatin_app/features/notes/ui/notes_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_note_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  Future<void> pump(WidgetTester t, FakeNoteRepository fake) async {
    await pumpApp(
      t,
      const NotesScreen(),
      overrides: [
        noteRepositoryProvider.overrideWithValue(fake),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 10)),
      ],
    );
    await t.pumpAndSettle();
  }

  testWidgets('urut terbaru diubah dulu, subtitle maksimal 2 baris', (t) async {
    await pump(
      t,
      FakeNoteRepository([
        note('n1', 'Lama', content: 'a\nb\nc\nd', updated: DateTime(2026, 11, 1)),
        note('n2', 'Baru', content: 'isi baru', updated: DateTime(2026, 11, 20)),
      ]),
    );
    final titles = t.widgetList<NoteCard>(find.byType(NoteCard)).map((c) => c.note.title).toList();
    expect(titles, ['Baru', 'Lama']);
    final sub = t.widget<Text>(find.text('a\nb\nc\nd'));
    expect(sub.maxLines, 2);
  });

  testWidgets('kosong → Belum ada catatan.', (t) async {
    await pump(t, FakeNoteRepository());
    expect(find.text('Belum ada catatan.'), findsOneWidget);
  });

  testWidgets('fetch gagal → ErrorRetry', (t) async {
    await pump(t, FakeNoteRepository()..failFetch = true);
    expect(find.text('Gagal memuat data.'), findsOneWidget);
  });

  testWidgets('kartu catatan menampilkan matkul dan waktu ubah', (t) async {
    await pump(t, FakeNoteRepository([note('n1', 'Rangkuman', updated: DateTime(2026, 11, 23, 8), courseId: 'c1')]));
    // "Kalkulus" juga muncul di chip filter; cek yang ada di kartu.
    expect(find.descendant(of: find.byType(NoteCard), matching: find.text('Kalkulus')), findsOneWidget);
    expect(find.text('Diubah 2 jam lalu'), findsOneWidget);
  });

  testWidgets('isi kosong tidak menampilkan baris isi', (t) async {
    await pump(t, FakeNoteRepository([note('n1', 'Judul saja', updated: DateTime(2026, 11, 21, 8))]));
    expect(find.text('Judul saja'), findsOneWidget);
    expect(find.text('Sab, 21 Nov'), findsOneWidget);
    final texts = t.widgetList<Text>(find.descendant(of: find.byType(NoteCard), matching: find.byType(Text)));
    expect(texts.length, 2); // judul + waktu ubah
  });
}
