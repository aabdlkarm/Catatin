import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import 'task.dart';

class TaskGroups {
  const TaskGroups({
    required this.overdue,
    required this.today,
    required this.upcoming,
    required this.noDate,
    required this.done,
  });

  final List<Task> overdue;
  final List<Task> today;
  final List<Task> upcoming;
  final List<Task> noDate;
  final List<Task> done;

  bool get isEmpty => overdue.isEmpty && today.isEmpty && upcoming.isEmpty && noDate.isEmpty && done.isEmpty;
}

/// Semua perbandingan memakai waktu lokal: tugas 23:30 hari ini tetap "Hari ini".
TaskGroups groupTasks(List<Task> tasks, DateTime now) {
  final today = dateOnly(now);
  final overdue = <Task>[], todayList = <Task>[], upcoming = <Task>[], noDate = <Task>[], done = <Task>[];
  for (final t in tasks) {
    final due = t.dueAt;
    if (t.isDone) {
      done.add(t);
    } else if (due == null) {
      noDate.add(t);
    } else if (due.isBefore(now)) {
      overdue.add(t);
    } else if (dateOnly(due) == today) {
      todayList.add(t);
    } else {
      upcoming.add(t);
    }
  }
  int byDue(Task a, Task b) => a.dueAt!.compareTo(b.dueAt!);
  int byCreatedDesc(Task a, Task b) => b.createdAt.compareTo(a.createdAt);
  return TaskGroups(
    overdue: overdue..sort(byDue),
    today: todayList..sort(byDue),
    upcoming: upcoming..sort(byDue),
    noDate: noDate..sort(byCreatedDesc),
    done: done..sort(byCreatedDesc),
  );
}

/// Isi kartu ringkasan di atas daftar tugas (UI-TASK-2).
class TaskSummary {
  const TaskSummary({required this.headline, required this.pills});

  final String headline;
  final List<String> pills;
}

TaskSummary summarize(TaskGroups g, [S? strings]) {
  final s = strings ?? S.current;
  return TaskSummary(
    headline: g.today.isEmpty ? s.noTasksToday : s.tasksToday(g.today.length),
    pills: [
      if (g.overdue.isNotEmpty) s.overdueCount(g.overdue.length),
      if (g.upcoming.isNotEmpty) s.upcomingCount(g.upcoming.length),
    ],
  );
}
