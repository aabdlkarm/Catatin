import 'package:catatin_app/core/ui/app_button.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:catatin_app/features/tasks/ui/task_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_task_repository.dart';
import '../../helpers/fake_pickers.dart';
import '../../helpers/pump_app.dart';

void main() {
  late FakeTaskRepository fake;
  setUp(() => fake = FakeTaskRepository());

  Future<void> pump(WidgetTester t, {List<DateTime?> dates = const [], List<TimeOfDay?> times = const []}) async {
    await pumpApp(
      t,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TaskFormScreen())),
            child: const Text('buka'),
          ),
        ),
      ),
      overrides: [
        taskRepositoryProvider.overrideWithValue(fake),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        ...fakePickers(dates: dates, times: times),
      ],
    );
    await t.tap(find.text('buka'));
    await t.pumpAndSettle();
  }

  testWidgets('judul hanya spasi → Wajib diisi', (t) async {
    await pump(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Judul *'), '   ');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(fake.added, isEmpty);
  });

  testWidgets('valid → tersimpan ter-trim dengan matkul dan deadline', (t) async {
    await pump(t, dates: [DateTime(2026, 11, 24)], times: [const TimeOfDay(hour: 23, minute: 30)]);
    await t.enterText(find.widgetWithText(TextFormField, 'Judul *'), '  Laporan ');
    await t.tap(find.text('Pilih deadline'));
    await t.pumpAndSettle();
    expect(find.text('Sel, 24 Nov 23:30'), findsOneWidget);
    await t.tap(find.text('Tanpa mata kuliah'));
    await t.pumpAndSettle();
    await t.tap(find.text('Kalkulus').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    final d = fake.added.single;
    expect(d.title, 'Laporan');
    expect(d.courseId, 'c1');
    expect(d.dueAt, DateTime(2026, 11, 24, 23, 30));
    expect(find.text('buka'), findsOneWidget);
  });

  testWidgets('pilih tanggal tanpa jam memakai 23:59', (t) async {
    await pump(t, dates: [DateTime(2026, 11, 24)], times: [null]);
    await t.tap(find.text('Pilih deadline'));
    await t.pumpAndSettle();
    expect(find.text('Sel, 24 Nov 23:59'), findsOneWidget);
  });

  testWidgets('Hapus deadline mengosongkan dueAt', (t) async {
    await pump(t, dates: [DateTime(2026, 11, 24)], times: [const TimeOfDay(hour: 9, minute: 0)]);
    await t.enterText(find.widgetWithText(TextFormField, 'Judul *'), 'Laporan');
    await t.tap(find.text('Pilih deadline'));
    await t.pumpAndSettle();
    await t.tap(find.text('Hapus deadline'));
    await t.pumpAndSettle();
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(fake.added.single.dueAt, isNull);
  });

  testWidgets('gagal simpan → SnackBar, form tetap', (t) async {
    fake.failWrite = true;
    await pump(t);
    await t.enterText(find.widgetWithText(TextFormField, 'Judul *'), 'Laporan');
    await t.tap(find.text('Simpan'));
    await t.pumpAndSettle();
    expect(find.text('Gagal menyimpan. Coba lagi.'), findsOneWidget);
    expect(find.text('Tugas Baru'), findsOneWidget);
  });

  testWidgets('memakai top bar baru dan tombol Simpan menempel', (t) async {
    await pump(t);
    expect(find.text('Tugas Baru'), findsOneWidget);
    expect(find.byTooltip('Kembali'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Simpan'), findsOneWidget);
  });
}
