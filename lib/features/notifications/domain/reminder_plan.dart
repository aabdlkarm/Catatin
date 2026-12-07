import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../courses/domain/course.dart';
import '../../settings/domain/app_settings.dart';
import '../../tasks/domain/task.dart';

enum ReminderKind { task, course }

/// Satu pengingat yang akan dijadwalkan di perangkat.
class Reminder {
  const Reminder({
    required this.id,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
    required this.route,
    this.weekly = false,
  });

  /// ID notifikasi Android (unik dalam satu rencana).
  final int id;
  final ReminderKind kind;

  /// Waktu lokal kemunculan pertama.
  final DateTime at;
  final String title;
  final String body;

  /// Rute yang dibuka saat notifikasi diketuk.
  final String route;

  /// Berulang setiap minggu pada hari & jam yang sama.
  final bool weekly;

  /// Kesamaan isi, agar rencana yang tidak berubah tidak dijadwalkan ulang.
  @override
  bool operator ==(Object other) =>
      other is Reminder &&
      other.id == id &&
      other.kind == kind &&
      other.at == at &&
      other.title == title &&
      other.body == body &&
      other.route == route &&
      other.weekly == weekly;

  @override
  int get hashCode => Object.hash(id, kind, at, title, body, route, weekly);
}

/// Android membatasi jumlah alarm per aplikasi; ambil tugas terdekat saja.
const maxTaskReminders = 60;
const _courseIdBase = 1;
const _taskIdBase = 1000;

/// Susun semua pengingat dari data saat ini. Murni (tanpa efek samping) agar mudah dites.
List<Reminder> planReminders({
  required List<Task> tasks,
  required List<Course> courses,
  required AppSettings settings,
  required DateTime now,
  required S strings,
}) {
  if (!settings.notificationsEnabled) return const [];
  final s = strings;
  final names = {for (final c in courses) c.id: c.name};
  final out = <Reminder>[];

  if (settings.classRemindersEnabled) {
    final sorted = [...courses]
      ..sort((a, b) {
        final d = a.dayOfWeek.compareTo(b.dayOfWeek);
        return d != 0 ? d : a.startMinute.compareTo(b.startMinute);
      });
    for (var i = 0; i < sorted.length; i++) {
      final c = sorted[i];
      out.add(
        Reminder(
          id: _courseIdBase + i,
          kind: ReminderKind.course,
          at: nextWeeklyOccurrence(now, c.dayOfWeek, c.startMinute - settings.classLeadMinutes),
          title: s.classReminderTitle(c.name),
          body: s.classReminderBody(
            settings.classLeadMinutes,
            '${formatMinute(c.startMinute)}–${formatMinute(c.endMinute)}',
            c.room,
          ),
          route: '/calendar',
          weekly: true,
        ),
      );
    }
  }

  if (settings.taskRemindersEnabled) {
    final lead = Duration(minutes: settings.taskLeadMinutes);
    final due = [
      for (final t in tasks)
        if (!t.isDone && t.dueAt != null && t.dueAt!.subtract(lead).isAfter(now)) t,
    ]..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
    for (var i = 0; i < due.length && i < maxTaskReminders; i++) {
      final t = due[i];
      out.add(
        Reminder(
          id: _taskIdBase + i,
          kind: ReminderKind.task,
          at: t.dueAt!.subtract(lead),
          title: s.taskReminderTitle(t.title),
          body: s.taskReminderBody(settings.taskLeadMinutes, formatMinute(t.dueAt!.hour * 60 + t.dueAt!.minute), names[t.courseId]),
          route: '/tasks',
        ),
      );
    }
  }
  return out;
}

/// Kemunculan berikutnya (setelah [now]) dari hari [dayOfWeek] (1 = Senin)
/// pada [minuteOfDay]. Menit negatif mundur ke hari sebelumnya (mis. kelas
/// 00:10 dengan pengingat 15 menit → 23:55 hari sebelumnya).
DateTime nextWeeklyOccurrence(DateTime now, int dayOfWeek, int minuteOfDay) {
  final today = dateOnly(now);
  // Rentang 0..8 hari selalu memuat dua kemunculan hari itu; yang pertama
  // setelah [now] dipakai (jam hari ini sudah lewat → minggu depan).
  for (var add = 0; add <= 8; add++) {
    final day = DateTime(today.year, today.month, today.day + add);
    if (day.weekday != dayOfWeek) continue;
    final at = DateTime(day.year, day.month, day.day, 0, minuteOfDay);
    if (at.isAfter(now)) return at;
  }
  throw StateError('unreachable');
}
