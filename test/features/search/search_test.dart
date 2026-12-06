import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/flashcards/domain/flashcard_repository.dart';
import 'package:catatin_app/features/notes/domain/note_repository.dart';
import 'package:catatin_app/features/search/domain/search.dart';
import 'package:catatin_app/features/search/ui/search_screen.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_flashcard_repository.dart';
import '../../fakes/fake_note_repository.dart';
import '../../fakes/fake_task_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  final tasks = [task('t1', title: 'Kuis Turunan', courseId: 'c1'), task('t2', title: 'Laporan praktikum')];
  final cards = [card('f1', 'Apa itu turunan?', 'Laju perubahan', courseId: 'c1'), card('f2', 'Ibukota', 'Jakarta')];
  final notes = [note('n1', 'Rangkuman Bab 2', content: 'Integral parsial', courseId: 'c1')];

  SearchResults run(String q, {SearchType? type, String? courseId}) => search(
    query: q,
    type: type,
    courseId: courseId,
    tasks: tasks,
    courses: [kalkulus],
    cards: cards,
    notes: notes,
  );

  test('matchesQuery: semua kata, tidak peka huruf besar', () {
    expect(matchesQuery('kuis TURUNAN', ['Kuis Turunan']), isTrue);
    expect(matchesQuery('kuis integral', ['Kuis Turunan']), isFalse);
    expect(matchesQuery('  ', ['apa saja']), isTrue);
    expect(matchesQuery('dr siti', [null, 'Dr. Siti']), isTrue); // tiap kata dicocokkan terpisah
    expect(matchesQuery('siti', [null, 'Dr. Siti']), isTrue);
  });

  test('mencari di semua jenis, termasuk nama matkul terkait', () {
    final r = run('turunan');
    expect(r.tasks.map((h) => h.task.id), ['t1']);
    expect(r.cards.map((h) => h.card.id), ['f1']);
    expect(r.notes, isEmpty);
    expect(run('kalkulus').total, 4); // matkul + tugas + kartu + catatan miliknya
    expect(run('A1.203').courses.single.course.id, 'c1'); // ruangan
    expect(run('jakarta').cards.single.card.id, 'f2'); // sisi belakang kartu
  });

  test('filter jenis dan matkul; query kosong tanpa filter = kosong', () {
    expect(run('').total, 0);
    expect(run('', type: SearchType.tasks).tasks.length, 2);
    expect(run('', courseId: 'c1').total, 4);
    expect(run('turunan', type: SearchType.cards).total, 1);
    expect(run('laporan', courseId: 'c1').total, 0);
  });

  testWidgets('layar cari: ketik, filter jenis, hasil dan jumlah', (t) async {
    await pumpApp(
      t,
      const SearchScreen(),
      overrides: [
        taskRepositoryProvider.overrideWithValue(FakeTaskRepository(tasks)),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        flashcardRepositoryProvider.overrideWithValue(FakeFlashcardRepository(cards)),
        noteRepositoryProvider.overrideWithValue(FakeNoteRepository(notes)),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 23, 10)),
      ],
    );
    await t.pumpAndSettle();
    expect(find.text('Ketik untuk mencari di semua data.'), findsOneWidget);

    await t.enterText(find.byKey(const ValueKey('search-field')), 'turunan');
    await t.pumpAndSettle();
    expect(find.text('Kuis Turunan'), findsOneWidget);
    expect(find.text('Apa itu turunan?'), findsOneWidget);
    expect(find.text('2 hasil'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('filter-SearchType.cards')));
    await t.pumpAndSettle();
    expect(find.text('Kuis Turunan'), findsNothing);
    expect(find.text('Apa itu turunan?'), findsOneWidget);

    // Ketuk kartu → jawaban tampil di bottom sheet.
    await t.tap(find.text('Apa itu turunan?'));
    await t.pumpAndSettle();
    expect(find.text('Laju perubahan'), findsWidgets);

    await t.tap(find.text('Tutup'));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const ValueKey('search-field')), 'tidakada');
    await t.pumpAndSettle();
    expect(find.text('Tidak ada hasil.'), findsOneWidget);
  });
}
