import 'dart:io';

import 'package:catatin_app/core/storage/local_store.dart';
import 'package:catatin_app/features/courses/domain/course_repository.dart';
import 'package:catatin_app/features/tasks/data/local_task_repository.dart';
import 'package:catatin_app/features/tasks/domain/task.dart';
import 'package:catatin_app/features/tasks/domain/task_repository.dart';
import 'package:catatin_app/features/tasks/ui/task_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_task_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('LocalTaskRepository.update', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('catatin_task_edit_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('mengubah isi tanpa mengubah status selesai dan waktu dibuat', () async {
      final repo = LocalTaskRepository(LocalStore(dir));
      await repo.add(TaskDraft(title: 'Kuis', description: 'bab 1', dueAt: DateTime(2026, 12, 9, 10)));
      final before = (await repo.fetchAll()).single;
      await repo.setDone(before.id, true);

      await repo.update(before.id, const TaskDraft(title: '  Kuis 2 ', description: '  '));

      final after = (await repo.fetchAll()).single;
      expect(after.title, 'Kuis 2');
      expect(after.description, isNull);
      expect(after.dueAt, isNull); // deadline dihapus
      expect(after.isDone, isTrue);
      expect(after.completedAt, isNotNull);
      expect(after.createdAt, before.createdAt);
    });
  });

  group('form ubah tugas', () {
    late FakeTaskRepository fake;
    setUp(
      () => fake = FakeTaskRepository([
        Task(
          id: 't1',
          title: 'Laporan',
          description: 'Bab 2',
          courseId: 'c1',
          isDone: false,
          createdAt: DateTime(2026, 11, 1),
        ),
      ]),
    );

    Future<void> pump(WidgetTester t, String id) async {
      await pumpApp(
        t,
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => TaskFormScreen(taskId: id))),
              child: const Text('buka'),
            ),
          ),
        ),
        overrides: [
          taskRepositoryProvider.overrideWithValue(fake),
          courseRepositoryProvider.overrideWithValue(FakeCourseRepository([kalkulus])),
        ],
      );
      await t.tap(find.text('buka'));
      await t.pumpAndSettle();
    }

    testWidgets('terisi data lama, simpan memanggil update lalu menutup form', (t) async {
      await pump(t, 't1');
      expect(find.text('Ubah Tugas'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Laporan'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Bab 2'), findsOneWidget);
      expect(find.text('Kalkulus'), findsOneWidget);

      await t.enterText(find.widgetWithText(TextFormField, 'Laporan'), 'Laporan akhir');
      await t.tap(find.text('Simpan'));
      await t.pumpAndSettle();

      final (id, d) = fake.updated.single;
      expect((id, d.title, d.description, d.courseId), ('t1', 'Laporan akhir', 'Bab 2', 'c1'));
      expect(fake.added, isEmpty);
      expect(find.text('buka'), findsOneWidget);
    });

    testWidgets('hapus dari form dengan konfirmasi', (t) async {
      await pump(t, 't1');
      await t.tap(find.byTooltip('Hapus'));
      await t.pumpAndSettle();
      expect(find.text('Hapus tugas?'), findsOneWidget);
      await t.tap(find.text('Hapus').last);
      await t.pumpAndSettle();
      expect(fake.deleted, ['t1']);
      expect(find.text('buka'), findsOneWidget);
    });

    testWidgets('tugas yang sudah tidak ada', (t) async {
      await pump(t, 'zzz');
      expect(find.text('Tugas tidak ditemukan. Mungkin sudah dihapus.'), findsOneWidget);
    });
  });
}
