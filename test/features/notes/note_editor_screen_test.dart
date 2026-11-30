import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';
import 'package:catatin_app/features/notes/ui/note_editor_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_note_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeNoteRepository fake;

  Future<void> pump(WidgetTester t, {String? noteId}) async {
    await pumpApp(
      t,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NoteEditorScreen(noteId: noteId))),
            child: const Text('buka'),
          ),
        ),
      ),
      overrides: [
        noteRepositoryProvider.overrideWithValue(fake),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
      ],
    );
    await t.tap(find.text('buka'));
    await t.pumpAndSettle();
  }

  setUp(() => fake = FakeNoteRepository([note('n1', 'Rangkuman Lama', content: 'isi lama')]));

  testWidgets('baru + judul kosong → Wajib diisi', (t) async {
    await pump(t);
    await t.tap(find.byTooltip('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(fake.added, isEmpty);
  });

  testWidgets('baru valid → tersimpan, ikon hapus tidak ada', (t) async {
    await pump(t);
    expect(find.byTooltip('Hapus'), findsNothing);
    await t.enterText(find.byKey(const ValueKey('note-title')), 'Rangkuman Bab 1');
    await t.enterText(find.byKey(const ValueKey('note-content')), 'Limit adalah');
    await t.tap(find.byTooltip('Simpan'));
    await t.pumpAndSettle();
    expect(fake.added.single.title, 'Rangkuman Bab 1');
    expect(fake.added.single.content, 'Limit adalah');
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('edit menampilkan isi lama dan memanggil update', (t) async {
    await pump(t, noteId: 'n1');
    expect(find.text('Rangkuman Lama'), findsOneWidget);
    expect(find.text('isi lama'), findsOneWidget);
    await t.enterText(find.text('isi lama'), 'isi baru');
    await t.tap(find.byTooltip('Simpan'));
    await t.pumpAndSettle();
    expect(fake.updated.single.$1, 'n1');
    expect(fake.updated.single.$2.content, 'isi baru');
  });

  testWidgets('hapus → konfirmasi → terhapus dan layar ditutup', (t) async {
    await pump(t, noteId: 'n1');
    await t.tap(find.byTooltip('Hapus'));
    await t.pumpAndSettle();
    expect(find.text('Hapus catatan?'), findsOneWidget);
    await t.tap(find.text('Hapus').last);
    await t.pumpAndSettle();
    expect(fake.deleted, ['n1']);
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('isi > 20000 karakter ditolak', (t) async {
    await pump(t);
    await t.enterText(find.byKey(const ValueKey('note-title')), 'A');
    await t.enterText(find.byKey(const ValueKey('note-content')), 'x' * 20001);
    await t.tap(find.byTooltip('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Maksimal 20000 karakter'), findsOneWidget);
    expect(fake.added, isEmpty);
  });

  testWidgets('gagal simpan → SnackBar, editor tetap', (t) async {
    fake.failWrite = true;
    await pump(t);
    await t.enterText(find.byKey(const ValueKey('note-title')), 'A');
    await t.tap(find.byTooltip('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('buka'), findsNothing);
  });

  testWidgets('matkul terhapus: simpan tidak mengirim course_id basi', (t) async {
    fake = FakeNoteRepository([note('n1', 'Lama', content: 'x', courseId: 'hilang')]);
    await pump(t, noteId: 'n1');
    await t.tap(find.byTooltip('Simpan'));
    await t.pumpAndSettle();
    expect(fake.updated.single.$2.courseId, isNull);
  });

  testWidgets('judul top bar baru vs ubah', (t) async {
    await pump(t);
    expect(find.text('Catatan Baru'), findsOneWidget);
    expect(find.text('Judul catatan'), findsOneWidget);
    expect(find.text('Mulai menulis…'), findsOneWidget);
    await t.tap(find.byTooltip('Kembali'));
    await t.pumpAndSettle();
    await t.tap(find.text('buka'));
    await t.pumpAndSettle();
    expect(find.text('Catatan Baru'), findsOneWidget);
  });

  testWidgets('mode ubah berjudul Catatan', (t) async {
    await pump(t, noteId: 'n1');
    expect(find.text('Catatan'), findsOneWidget);
    expect(find.text('Catatan Baru'), findsNothing);
  });

  testWidgets('dialog hapus menyebut judul catatan', (t) async {
    fake = FakeNoteRepository([note('n1', 'Rangkuman', content: 'x')]);
    await pump(t, noteId: 'n1');
    await t.tap(find.byTooltip('Hapus'));
    await t.pumpAndSettle();
    expect(find.text('Catatan "Rangkuman" akan dihapus permanen.'), findsOneWidget);
    await t.tap(find.text('Batal'));
    await t.pumpAndSettle();
    expect(fake.deleted, isEmpty);
    expect(find.text('Rangkuman'), findsOneWidget);
  });
}
