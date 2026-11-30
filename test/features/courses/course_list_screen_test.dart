import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/courses/ui/course_list_screen.dart';
import 'package:catatin_app/core/ui/app_fab.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_course_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('menampilkan nama dan jadwal', (t) async {
    final fake = FakeCourseRepository([kalkulus]);
    await pumpApp(t, const CourseListScreen(), overrides: [courseRepositoryProvider.overrideWithValue(fake)]);
    await t.pumpAndSettle();
    expect(find.text('Kalkulus'), findsOneWidget);
    expect(find.text('Senin · 08:00–09:40 · A1.203'), findsOneWidget);
  });

  testWidgets('hapus lewat konfirmasi', (t) async {
    final fake = FakeCourseRepository([kalkulus]);
    await pumpApp(t, const CourseListScreen(), overrides: [courseRepositoryProvider.overrideWithValue(fake)]);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Hapus'));
    await t.pumpAndSettle();
    expect(find.text('Hapus mata kuliah?'), findsOneWidget);
    expect(find.text('Tugas, flashcard, dan catatan terkait tidak ikut terhapus.'), findsOneWidget);
    await t.tap(find.text('Hapus').last);
    await t.pumpAndSettle();
    expect(fake.deleted, ['c1']);
    expect(find.text('Kalkulus'), findsNothing);
  });

  testWidgets('kosong menampilkan pesan', (t) async {
    await pumpApp(
      t,
      const CourseListScreen(),
      overrides: [courseRepositoryProvider.overrideWithValue(FakeCourseRepository())],
    );
    await t.pumpAndSettle();
    expect(find.text('Belum ada mata kuliah.'), findsOneWidget);
  });

  testWidgets('fetch gagal → ErrorRetry, Coba lagi memuat ulang', (t) async {
    final fake = FakeCourseRepository([kalkulus])..failFetch = true;
    await pumpApp(t, const CourseListScreen(), overrides: [courseRepositoryProvider.overrideWithValue(fake)]);
    await t.pumpAndSettle();
    expect(find.text('Gagal memuat data.'), findsOneWidget);
    fake.failFetch = false;
    await t.tap(find.text('Coba lagi'));
    await t.pumpAndSettle();
    expect(find.text('Kalkulus'), findsOneWidget);
  });

  testWidgets('layar penuh tanpa nav: FAB tidak diangkat', (t) async {
    final fake = FakeCourseRepository([kalkulus]);
    await pumpApp(t, const CourseListScreen(), overrides: [courseRepositoryProvider.overrideWithValue(fake)]);
    await t.pumpAndSettle();
    expect(t.widget<AppFab>(find.byType(AppFab)).aboveNav, isFalse);
  });
}
