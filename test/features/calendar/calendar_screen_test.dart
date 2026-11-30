import 'package:catatin_app/core/format.dart';
import 'package:catatin_app/core/riverpod.dart';
import 'package:catatin_app/features/calendar/ui/calendar_screen.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_task_repository.dart';

void main() {
  final now = DateTime(2026, 11, 23, 10);

  Future<GoRouter> pump(WidgetTester t) async {
    await initializeDateFormatting('id_ID');
    final router = GoRouter(
      initialLocation: '/calendar',
      routes: [
        GoRoute(
          path: '/calendar',
          builder: (_, _) => const CalendarScreen(),
          routes: [
            GoRoute(
              path: 'courses',
              builder: (_, _) => const Text('DAFTAR'),
              routes: [GoRoute(path: 'new', builder: (_, _) => const Text('BARU'))],
            ),
          ],
        ),
      ],
    );
    await t.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [
          courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
          taskRepositoryProvider.overrideWithValue(
            FakeTaskRepository([
              task('t1', title: 'Kuis Bab 3', due: DateTime(2026, 11, 23, 13)),
              task('t2', title: 'Makalah', due: DateTime(2026, 11, 25, 9)),
            ]),
          ),
          clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await t.pumpAndSettle();
    return router;
  }

  testWidgets('hari ini menampilkan matkul dan tugas', (t) async {
    await pump(t);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('Senin, 23 November'), findsOneWidget);
    expect(find.text('Kalkulus'), findsOneWidget);
    expect(find.text('08:00–09:40 · A1.203 · Dr. Siti'), findsOneWidget);
    expect(find.text('Kuis Bab 3'), findsOneWidget);
  });

  testWidgets('tap tanggal lain mengganti daftar', (t) async {
    await pump(t);
    await t.tap(find.byKey(const ValueKey('day-2026-11-25')));
    await t.pumpAndSettle();
    expect(find.text('Rabu, 25 November'), findsOneWidget);
    expect(find.text('Makalah'), findsOneWidget);
    expect(find.text('Kalkulus'), findsNothing);
  });

  testWidgets('hari dengan jadwal punya penanda', (t) async {
    await pump(t);
    expect(find.byKey(const ValueKey('dot-2026-11-23')), findsOneWidget);
    expect(find.byKey(const ValueKey('dot-2026-11-24')), findsNothing);
    expect(find.byKey(const ValueKey('dot-2026-11-30')), findsOneWidget); // Senin berikutnya
  });

  testWidgets('pindah bulan dan mode minggu', (t) async {
    await pump(t);
    await t.tap(find.byTooltip('Bulan berikutnya'));
    await t.pumpAndSettle();
    expect(find.text('Desember 2026'), findsOneWidget);
    await t.tap(find.text('Minggu'));
    await t.pumpAndSettle();
    expect(find.text('Minggu'), findsWidgets);
    expect(find.byKey(const ValueKey('day-2026-11-26')), findsNothing);
  });

  testWidgets('FAB membuka form matkul, ikon daftar membuka daftar', (t) async {
    final router = await pump(t);
    await t.tap(find.byTooltip('Tambah mata kuliah'));
    await t.pumpAndSettle();
    expect(find.text('BARU'), findsOneWidget);
    router.go('/calendar');
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Daftar mata kuliah'));
    await t.pumpAndSettle();
    expect(find.text('DAFTAR'), findsOneWidget);
  });

  testWidgets('agenda memakai kartu dengan meta jam·ruangan·dosen', (t) async {
    await pump(t);
    expect(find.text('2 agenda'), findsOneWidget);
    expect(find.text('08:00–09:40 · A1.203 · Dr. Siti'), findsOneWidget);
    expect(find.text('Tugas · 13:00'), findsOneWidget);
  });

  testWidgets('hari tanpa agenda menampilkan copy v1', (t) async {
    await pump(t);
    await t.tap(find.byKey(const ValueKey('day-2026-11-29')));
    await t.pumpAndSettle();
    expect(find.text('Tidak ada jadwal atau tugas.'), findsOneWidget);
    expect(find.text('0 agenda'), findsOneWidget);
  });

  testWidgets('kembali ke mode Bulan', (t) async {
    await pump(t);
    await t.tap(find.text('Minggu'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('day-2026-11-26')), findsOneWidget);
    expect(find.byKey(const ValueKey('day-2026-11-05')), findsNothing);
    await t.tap(find.text('Bulan'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('day-2026-11-05')), findsOneWidget);
  });

  testWidgets('layar 320dp teks 1.3x tanpa overflow', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(t);
    expect(t.takeException(), isNull);
  });
}
