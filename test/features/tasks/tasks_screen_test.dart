import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/core/ui/section_header.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/profile/domain/profile_repository.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:catatin_app/features/tasks/ui/tasks_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_profile_repository.dart';
import '../../fakes/fake_task_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  final now = DateTime(2026, 11, 23, 10, 0);

  Future<FakeTaskRepository> pump(WidgetTester t, List<dynamic> tasks, {FakeProfileRepository? profile}) async {
    final fake = FakeTaskRepository(tasks.cast());
    await pumpApp(
      t,
      const TasksScreen(),
      overrides: [
        taskRepositoryProvider.overrideWithValue(fake),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        profileRepositoryProvider.overrideWithValue(profile ?? FakeProfileRepository()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await t.pumpAndSettle();
    return fake;
  }

  testWidgets('hanya header grup yang berisi', (t) async {
    await pump(t, [task('a', due: DateTime(2026, 11, 20)), task('b', due: DateTime(2026, 11, 23, 23, 30))]);
    // Label yang sama juga dipakai chip filter cepat; cek judul seksi saja.
    Finder header(String s) => find.widgetWithText(SectionHeader, s);
    expect(header('Terlambat'), findsOneWidget);
    expect(header('Hari ini'), findsOneWidget);
    expect(header('Akan datang'), findsNothing);
    expect(header('Selesai'), findsNothing);
  });

  testWidgets('kosong menampilkan pesan', (t) async {
    await pump(t, []);
    expect(find.text('Belum ada tugas. Tekan + untuk menambah.'), findsOneWidget);
  });

  testWidgets('item menampilkan nama matkul dan deadline', (t) async {
    await pump(t, [task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13), courseId: 'c1')]);
    expect(find.text('Kuis'), findsOneWidget);
    expect(find.text('Kalkulus · Sel, 24 Nov 13:00'), findsOneWidget);
  });

  testWidgets('centang memanggil setDone dan pindah ke Selesai', (t) async {
    final fake = await pump(t, [task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13))]);
    await t.tap(find.byKey(const ValueKey('check-t1')));
    await t.pumpAndSettle();
    expect(fake.doneCalls, [('t1', true)]);
    expect(find.widgetWithText(SectionHeader, 'Selesai'), findsOneWidget);
  });

  testWidgets('swipe hapus lalu Urungkan', (t) async {
    final fake = await pump(t, [task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13))]);
    await t.drag(find.text('Kuis'), const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(fake.deleted, ['t1']);
    expect(find.text('Tugas dihapus'), findsOneWidget);
    await t.tap(find.text('Urungkan'));
    await t.pumpAndSettle();
    expect(fake.restored.single.id, 't1');
    expect(find.text('Kuis'), findsOneWidget);
  });

  testWidgets('fetch gagal menampilkan ErrorRetry', (t) async {
    final fake = FakeTaskRepository()..failFetch = true;
    await pumpApp(
      t,
      const TasksScreen(),
      overrides: [
        taskRepositoryProvider.overrideWithValue(fake),
        courseRepositoryProvider.overrideWithValue(FakeCourseRepository()),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    await t.pumpAndSettle();
    expect(find.text('Gagal memuat data.'), findsOneWidget);
  });

  testWidgets('swipe hapus dengan latensi jaringan tetap menampilkan Urungkan', (t) async {
    final fake = await pump(t, [task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13))]);
    fake.latency = const Duration(milliseconds: 300);
    await t.drag(find.text('Kuis'), const Offset(-500, 0));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(fake.deleted, ['t1']);
    expect(find.text('Tugas dihapus'), findsOneWidget);
    await t.tap(find.text('Urungkan'));
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(fake.restored.single.id, 't1');
  });

  testWidgets('hapus gagal dengan latensi menampilkan pesan dan tugas kembali', (t) async {
    final fake = await pump(t, [task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13))]);
    fake
      ..latency = const Duration(milliseconds: 300)
      ..failWrite = true;
    await t.drag(find.text('Kuis'), const Offset(-500, 0));
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 400));
    await t.pumpAndSettle();
    expect(find.text('Gagal menghapus. Coba lagi.'), findsOneWidget);
    expect(find.text('Kuis'), findsOneWidget);
  });

  testWidgets('Urungkan gagal menampilkan pesan', (t) async {
    final fake = await pump(t, [task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13))]);
    fake.failRestore = true;
    await t.drag(find.text('Kuis'), const Offset(-500, 0));
    await t.pumpAndSettle();
    await t.tap(find.text('Urungkan'));
    await t.pumpAndSettle();
    expect(find.text('Gagal mengembalikan tugas.'), findsOneWidget);
  });

  testWidgets('header menyapa nama profil dan kartu ringkasan tampil', (t) async {
    await pump(t, [task('a', due: DateTime(2026, 11, 20)), task('b', due: DateTime(2026, 11, 23, 23, 30))]);
    expect(find.text('Budi Santoso 👋'), findsOneWidget);
    expect(find.text('1 tugas hari ini'), findsOneWidget);
    expect(find.text('1 terlambat'), findsOneWidget);
  });

  testWidgets('profil gagal: sapaan polos, daftar tetap tampil', (t) async {
    await pump(t, [
      task('t1', title: 'Kuis', due: DateTime(2026, 11, 24, 13)),
    ], profile: FakeProfileRepository()..failFetch = true);
    expect(find.text('Halo 👋'), findsOneWidget);
    expect(find.text('Kuis'), findsOneWidget);
  });

  testWidgets('judul 200 karakter dipotong 2 baris tanpa overflow', (t) async {
    final long = 'Laporan praktikum ' * 12; // >200
    await pump(t, [task('t1', title: long.substring(0, 200), due: DateTime(2026, 11, 24))]);
    expect(t.takeException(), isNull);
    expect(t.widget<Text>(find.textContaining('Laporan praktikum')).maxLines, 2);
  });

  testWidgets('layar 320dp teks 1.3x tanpa overflow', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(t, [
      task('a', title: 'Laporan praktikum fisika dasar', due: DateTime(2026, 11, 20), courseId: 'c1'),
      task('b', title: 'Kuis', due: DateTime(2026, 11, 23, 23, 30)),
      task('c', title: 'Baca bab 4', due: DateTime(2026, 11, 25, 8), courseId: 'c1'),
    ]);
    expect(t.takeException(), isNull);
  });

  testWidgets('tugas selesai: judul dicoret, tooltip Tandai belum selesai', (t) async {
    await pump(t, [task('t1', title: 'Kuis', done: true)]);
    expect(t.widget<Text>(find.text('Kuis')).style!.decoration, TextDecoration.lineThrough);
    expect(find.byTooltip('Tandai belum selesai'), findsOneWidget);
  });

  testWidgets('filter cepat status dan matkul', (t) async {
    await pump(t, [
      task('a', title: 'Lewat', due: DateTime(2026, 11, 20)),
      task('b', title: 'Kalkulus nanti', due: DateTime(2026, 11, 25), courseId: 'c1'),
      task('c', title: 'Beres', done: true),
    ]);
    expect(find.text('Lewat'), findsOneWidget);
    expect(find.text('Beres'), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('filter-TaskStatusFilter.overdue')));
    await t.pumpAndSettle();
    expect(find.text('Lewat'), findsOneWidget);
    expect(find.text('Kalkulus nanti'), findsNothing);
    expect(find.text('Beres'), findsNothing);

    await t.tap(find.byKey(const ValueKey('filter-TaskStatusFilter.all')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const ValueKey('filter-c1')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('filter-c1')));
    await t.pumpAndSettle();
    expect(find.text('Kalkulus nanti'), findsOneWidget);
    expect(find.text('Lewat'), findsNothing);

    // Status yang tak cocok dengan matkul → pesan kosong + tombol reset.
    await t.ensureVisible(find.byKey(const ValueKey('filter-TaskStatusFilter.done')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('filter-TaskStatusFilter.done')));
    await t.pumpAndSettle();
    expect(find.text('Tidak ada tugas yang cocok dengan filter.'), findsOneWidget);
    await t.tap(find.widgetWithText(TextButton, 'Semua'));
    await t.pumpAndSettle();
    expect(find.text('Lewat'), findsOneWidget);
    expect(find.text('Beres'), findsOneWidget);
  });

  testWidgets('kartu ringkasan tetap menghitung semua tugas saat difilter', (t) async {
    await pump(t, [task('a', due: DateTime(2026, 11, 20)), task('b', due: DateTime(2026, 11, 23, 23, 30))]);
    await t.tap(find.byKey(const ValueKey('filter-TaskStatusFilter.done')));
    await t.pumpAndSettle();
    expect(find.text('1 tugas hari ini'), findsOneWidget);
    expect(find.text('1 terlambat'), findsOneWidget);
  });
}
