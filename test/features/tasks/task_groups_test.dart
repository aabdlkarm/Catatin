import 'package:catatin_app/features/tasks/domain/task_groups.dart';
import 'package:catatin_app/features/tasks/ui/summary_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../fakes/fake_task_repository.dart';

void main() {
  final now = DateTime(2026, 11, 23, 10, 0);

  test('mengelompokkan dan mengurutkan sesuai PRD', () {
    final g = groupTasks([
      task('t2330', due: DateTime(2026, 11, 23, 23, 30)),
      task('t0900', due: DateTime(2026, 11, 23, 9, 0)),
      task('t24', due: DateTime(2026, 11, 24, 0, 0)),
      task('t20', due: DateTime(2026, 11, 20)),
      task('t1100', due: DateTime(2026, 11, 23, 11, 0)),
      task('older', created: DateTime(2026, 11, 1)),
      task('newer', created: DateTime(2026, 11, 2)),
      task('doneYesterday', due: DateTime(2026, 11, 22), done: true),
    ], now);
    expect(g.overdue.map((t) => t.id), ['t20', 't0900']);
    expect(g.today.map((t) => t.id), ['t1100', 't2330']);
    expect(g.upcoming.map((t) => t.id), ['t24']);
    expect(g.noDate.map((t) => t.id), ['newer', 'older']);
    expect(g.done.map((t) => t.id), ['doneYesterday']);
  });

  test('selesai diurut terbaru dibuat dulu', () {
    final g = groupTasks([
      task('a', done: true, created: DateTime(2026, 11, 1)),
      task('b', done: true, created: DateTime(2026, 11, 5)),
    ], now);
    expect(g.done.map((t) => t.id), ['b', 'a']);
  });

  test('isEmpty', () {
    expect(groupTasks([], now).isEmpty, isTrue);
  });

  test('summarize menghitung hari ini, terlambat, akan datang', () {
    final g = groupTasks([
      task('a', due: DateTime(2026, 11, 20)),
      task('b', due: DateTime(2026, 11, 23, 13)),
      task('c', due: DateTime(2026, 11, 23, 23, 30)),
      task('d', due: DateTime(2026, 11, 25)),
      task('e', due: DateTime(2026, 11, 26)),
    ], DateTime(2026, 11, 23, 10));
    final s = summarize(g);
    expect(s.headline, '2 tugas hari ini');
    expect(s.pills, ['1 terlambat', '2 akan datang']);
  });

  test('summarize tanpa tugas hari ini', () {
    final s = summarize(groupTasks([task('x')], DateTime(2026, 11, 23, 10)));
    expect(s.headline, 'Tidak ada tugas hari ini');
    expect(s.pills, isEmpty);
  });

  test('summaryOverline huruf besar id_ID', () async {
    await initializeDateFormatting('id_ID');
    expect(summaryOverline(DateTime(2026, 11, 23)), 'HARI INI · SENIN, 23 NOV');
  });
}
