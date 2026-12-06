import 'package:catatin_app/core/l10n/strings.dart';
import 'package:catatin_app/features/courses/domain/course.dart';
import 'package:catatin_app/features/notifications/domain/reminder_plan.dart';
import 'package:catatin_app/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_course_repository.dart';
import '../../fakes/fake_task_repository.dart';

void main() {
  // Senin 23 Nov 2026, 10:00.
  final now = DateTime(2026, 11, 23, 10);

  List<Reminder> plan({List<dynamic> tasks = const [], List<Course> courses = const [], AppSettings? settings, S? s}) =>
      planReminders(
        tasks: tasks.cast(),
        courses: courses,
        settings: settings ?? const AppSettings(),
        now: now,
        strings: s ?? S.id,
      );

  test('nextWeeklyOccurrence', () {
    // Senin 08:00 sudah lewat → Senin depan.
    expect(nextWeeklyOccurrence(now, 1, 8 * 60), DateTime(2026, 11, 30, 8));
    // Senin 13:00 masih nanti → hari ini.
    expect(nextWeeklyOccurrence(now, 1, 13 * 60), DateTime(2026, 11, 23, 13));
    // Rabu 07:45.
    expect(nextWeeklyOccurrence(now, 3, 7 * 60 + 45), DateTime(2026, 11, 25, 7, 45));
    // Menit negatif mundur ke malam sebelumnya: Selasa 00:10 − 15 menit = Senin 23:55.
    expect(nextWeeklyOccurrence(now, 2, 10 - 15), DateTime(2026, 11, 23, 23, 55));
  });

  test('pengingat tugas: hanya belum selesai, di masa depan, urut terdekat', () {
    final r = plan(
      tasks: [
        task('later', title: 'Laporan', due: DateTime(2026, 11, 25, 9)),
        task('soon', title: 'Kuis', due: DateTime(2026, 11, 23, 13), courseId: 'c1'),
        task('past', due: DateTime(2026, 11, 22)),
        task('tooClose', due: DateTime(2026, 11, 23, 10, 30)), // 1 jam sebelum = sudah lewat
        task('done', done: true, due: DateTime(2026, 11, 26)),
        task('nodate'),
      ],
      courses: [kalkulus],
      settings: const AppSettings(classRemindersEnabled: false),
    );
    expect(r.map((x) => x.at), [DateTime(2026, 11, 23, 12), DateTime(2026, 11, 25, 8)]);
    expect(r.first.title, 'Deadline: Kuis');
    expect(r.first.body, '1 jam lagi · 13:00 · Kalkulus');
    expect(r.first.route, '/tasks');
    expect(r.map((x) => x.id).toSet().length, 2);
  });

  test('pengingat kelas mingguan memakai jeda dan ruangan', () {
    final r = plan(courses: [kalkulus], settings: const AppSettings(taskRemindersEnabled: false, classLeadMinutes: 10));
    expect(r.single.weekly, isTrue);
    expect(r.single.kind, ReminderKind.course);
    expect(r.single.at, DateTime(2026, 11, 30, 7, 50));
    expect(r.single.body, 'Mulai 10 menit lagi · 08:00–09:40 · A1.203');
  });

  test('saklar utama mati → tidak ada pengingat; bahasa Inggris', () {
    expect(plan(courses: [kalkulus], settings: const AppSettings(notificationsEnabled: false)), isEmpty);
    final en = plan(tasks: [task('a', title: 'Quiz', due: DateTime(2026, 11, 24, 9))], s: S.en);
    expect(en.single.title, 'Due: Quiz');
    expect(en.single.body, 'in 1 hour · 09:00');
  });

  test('dibatasi maxTaskReminders', () {
    final many = [for (var i = 0; i < maxTaskReminders + 10; i++) task('t$i', due: DateTime(2026, 12, 1 + i % 20, 12))];
    expect(plan(tasks: many).length, maxTaskReminders);
  });
}
