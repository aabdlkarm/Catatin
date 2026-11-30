import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/courses/ui/course_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../helpers/fake_pickers.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeCourseRepository fake;
  setUp(() => fake = FakeCourseRepository());

  Future<void> pump(WidgetTester t, {List<TimeOfDay?> times = const [], String? courseId}) => pumpApp(
    t,
    Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => CourseFormScreen(courseId: courseId))),
            child: const Text('buka'),
          ),
        ),
      ),
    ),
    overrides: [
      courseRepositoryProvider.overrideWithValue(fake),
      ...fakePickers(times: times),
    ],
  );

  Future<void> open(WidgetTester t) async {
    await t.tap(find.text('buka'));
    await t.pumpAndSettle();
  }

  testWidgets('simpan tanpa nama → Wajib diisi, repo tidak dipanggil', (t) async {
    await pump(t);
    await open(t);
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(fake.added, isEmpty);
  });

  testWidgets('jam selesai <= jam mulai ditolak', (t) async {
    await pump(t, times: [const TimeOfDay(hour: 10, minute: 0), const TimeOfDay(hour: 10, minute: 0)]);
    await open(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Nama *'), 'Kalkulus');
    await t.tap(find.text('08:00'));
    await t.pumpAndSettle();
    await t.tap(find.text('09:40'));
    await t.pumpAndSettle();
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Jam selesai harus setelah jam mulai'), findsOneWidget);
    expect(fake.added, isEmpty);
  });

  testWidgets('form valid → tersimpan dan layar ditutup', (t) async {
    await pump(t);
    await open(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Nama *'), '  Kalkulus ');
    await t.enterText(find.widgetWithText(TextFormField, 'Ruangan'), 'A1.203');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.added.single.name, 'Kalkulus');
    expect(fake.added.single.room, 'A1.203');
    expect(fake.added.single.dayOfWeek, 1);
    expect(fake.added.single.startMinute, 480);
    expect(fake.added.single.endMinute, 580);
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('repo gagal → SnackBar dan form tetap terbuka', (t) async {
    fake.failWrite = true;
    await pump(t);
    await open(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Nama *'), 'Kalkulus');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('Mata Kuliah Baru'), findsOneWidget);
  });

  testWidgets('mode ubah mengisi data lama dan memanggil update', (t) async {
    fake.items.add(kalkulus);
    await pump(t, courseId: 'c1');
    await open(t);
    expect(find.text('Ubah Mata Kuliah'), findsOneWidget);
    expect(find.text('Kalkulus'), findsOneWidget);
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.updated.single.$1, 'c1');
  });

  Finder swatches() => find.byWidgetPredicate(
    (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('swatch-'),
  );

  const legacy = Course(
    id: 'c9',
    name: 'Fisika',
    dayOfWeek: 2,
    startMinute: 600,
    endMinute: 700,
    color: 0xFFFF9800, // oranye palet v1
  );

  bool isSelected(WidgetTester t, String key) => t
      .widgetList<Semantics>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(Semantics)))
      .any((s) => s.properties.selected == true);

  testWidgets('swatch warna lama terpilih dan tetap tersimpan', (t) async {
    fake.items.add(legacy);
    await pump(t, courseId: 'c9');
    await open(t);
    expect(find.byKey(const ValueKey('swatch-ffff9800')), findsOneWidget);
    expect(swatches(), findsNWidgets(9));
    expect(isSelected(t, 'swatch-ffff9800'), isTrue);
    expect(isSelected(t, 'swatch-ff6c52e7'), isFalse);
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.updated.single.$2.color, 0xFFFF9800);
  });

  testWidgets('mode tambah: 8 swatch palet, default pertama', (t) async {
    await pump(t);
    await open(t);
    expect(swatches(), findsNWidgets(8));
    expect(isSelected(t, 'swatch-ff6c52e7'), isTrue);
  });

  testWidgets('palet baru: pilih warna kuning', (t) async {
    await pump(t);
    await open(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Nama *'), 'Kalkulus');
    await t.ensureVisible(find.byKey(const ValueKey('swatch-fff0a92b')));
    await t.tap(find.byKey(const ValueKey('swatch-fff0a92b')));
    await t.pumpAndSettle();
    expect(isSelected(t, 'swatch-fff0a92b'), isTrue);
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.added.single.color, 0xFFF0A92B);
  });

  testWidgets('hapus dari form meminta konfirmasi dengan copy CAL-5', (t) async {
    fake.items.add(kalkulus);
    await pump(t, courseId: 'c1');
    await open(t);
    await t.tap(find.text('Hapus mata kuliah'));
    await t.pumpAndSettle();
    expect(find.text('Hapus mata kuliah?'), findsOneWidget);
    expect(find.text('Tugas, flashcard, dan catatan terkait tidak ikut terhapus.'), findsOneWidget);
    await t.tap(find.text('Batal'));
    await t.pumpAndSettle();
    expect(fake.deleted, isEmpty);
    expect(find.text('Ubah Mata Kuliah'), findsOneWidget);

    await t.tap(find.text('Hapus mata kuliah'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hapus'));
    await t.pumpAndSettle();
    expect(fake.deleted, ['c1']);
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('mode tambah tidak punya tombol hapus', (t) async {
    await pump(t);
    await open(t);
    expect(find.text('Hapus mata kuliah'), findsNothing);
  });

  testWidgets('hapus dari form gagal → pesan, form tetap terbuka', (t) async {
    fake.items.add(kalkulus);
    await pump(t, courseId: 'c1');
    await open(t);
    fake.failWrite = true;
    await t.tap(find.text('Hapus mata kuliah'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hapus'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menghapus. Coba lagi.'), findsOneWidget);
    expect(find.text('Ubah Mata Kuliah'), findsOneWidget);
  });
}
