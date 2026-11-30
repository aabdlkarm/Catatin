import '../../../core/format.dart';
import '../../courses/domain/course.dart';
import '../../tasks/domain/task.dart';

sealed class CalendarEntry {
  const CalendarEntry();
}

class CourseEntry extends CalendarEntry {
  const CourseEntry(this.course);
  final Course course;
}

class TaskEntry extends CalendarEntry {
  const TaskEntry(this.task);
  final Task task;
}

/// Matkul yang jadwalnya jatuh pada hari [day] (urut jam mulai), lalu tugas
/// yang deadline lokalnya di tanggal [day] (urut jam, termasuk yang selesai).
List<CalendarEntry> entriesForDay(DateTime day, List<Course> courses, List<Task> tasks) {
  final d = dateOnly(day);
  final cs = courses.where((c) => c.dayOfWeek == d.weekday).toList()
    ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
  final ts = tasks.where((t) => t.dueAt != null && dateOnly(t.dueAt!) == d).toList()
    ..sort((a, b) => a.dueAt!.compareTo(b.dueAt!));
  return [for (final c in cs) CourseEntry(c), for (final t in ts) TaskEntry(t)];
}

/// Senin pada minggu yang memuat [day]. Memakai konstruktor tanggal (bukan
/// penjumlahan Duration) agar aman dari pergeseran DST.
DateTime startOfWeek(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

/// 6 minggu × 7 hari untuk bulan [month], dimulai hari Senin.
List<DateTime> monthGridDays(DateTime month) {
  final start = startOfWeek(DateTime(month.year, month.month, 1));
  return [for (var i = 0; i < 42; i++) DateTime(start.year, start.month, start.day + i)];
}

List<DateTime> weekDays(DateTime day) {
  final start = startOfWeek(day);
  return [for (var i = 0; i < 7; i++) DateTime(start.year, start.month, start.day + i)];
}

/// Warna titik penanda tugas di kalender (= token `CatatinColors.yellow`).
const int taskMarkerColor = 0xFFF0A92B;

/// Warna titik penanda tanggal [day] (UI-CAL-2): warna matkul hari itu urut jam
/// mulai, lalu satu [taskMarkerColor] jika ada tugas ber-deadline di tanggal
/// itu. Maksimal 3.
List<int> dayMarkers(DateTime day, List<Course> courses, List<Task> tasks) {
  final d = dateOnly(day);
  final cs = courses.where((c) => c.dayOfWeek == d.weekday).toList()
    ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
  final hasTask = tasks.any((t) => t.dueAt != null && dateOnly(t.dueAt!) == d);
  return [for (final c in cs) c.color, if (hasTask) taskMarkerColor].take(3).toList();
}
