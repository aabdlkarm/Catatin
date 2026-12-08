import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/filter_chips.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/ui/courses_controller.dart';
import '../../flashcards/ui/flashcards_controller.dart';
import '../../profile/ui/profile_controller.dart';
import '../domain/task.dart';
import '../domain/task_filter.dart';
import '../domain/task_groups.dart';
import 'summary_card.dart';
import 'task_card.dart';
import 'tasks_controller.dart';
import 'today_overview_card.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final s = context.s;
    final tasks = ref.watch(tasksControllerProvider);
    final coursesAsync = ref.watch(coursesControllerProvider);
    final courses = coursesAsync.value ?? const [];
    final cards = ref.watch(flashcardsControllerProvider).value ?? const [];
    final rawFilter = ref.watch(taskFilterProvider);
    // Filter ke matkul yang sudah dihapus diperlakukan sebagai "Semua".
    final filter = rawFilter.withCourse(sanitizeCourseId(coursesAsync, rawFilter.courseId));
    // Profil belum termuat / gagal: sapaan polos, daftar tetap tampil.
    final profile = ref.watch(profileControllerProvider).value;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(68),
        child: SafeArea(
          bottom: false,
          child: GreetingHeader(
            name: profile?.fullName ?? '',
            avatarPath: profile?.avatarPath,
            initials: profile?.initials ?? '?',
            actions: [
              TopBarAction(icon: Icons.search_rounded, tooltip: s.search, onPressed: () => context.push('/search')),
              TopBarAction(
                icon: Icons.calendar_month_rounded,
                tooltip: s.calendar,
                onPressed: () => context.go('/calendar'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: AppFab(tooltip: s.addTask, onPressed: () => context.push('/tasks/new')),
      body: tasks.when(
        loading: () => const SkeletonList(hero: true),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(tasksControllerProvider)),
        data: (list) {
          final now = ref.watch(clockProvider)();
          final todayCourses = courses.where((c) => c.dayOfWeek == now.weekday).toList()
            ..sort((a, b) => a.startMinute.compareTo(b.startMinute));
          final dueCardsCount = cards.where((f) => f.isDue(now)).length;

          if (list.isEmpty && todayCourses.isEmpty && dueCardsCount == 0) {
            return EmptyState(icon: Icons.checklist_rounded, tileGradient: cc.primaryGradient, message: s.noTasks);
          }
          // Kartu ringkasan selalu memakai semua tugas; daftar di bawahnya ikut filter.
          final all = groupTasks(list, now);
          final g = groupTasks(applyTaskFilter(list, filter, now), now);
          final notifier = ref.read(taskFilterProvider.notifier);
          final urgentTasksCount = all.overdue.length + all.today.length;

          return ListView(
            // Ruang untuk nav mengambang + FAB di atasnya.
            padding: EdgeInsets.fromLTRB(0, 8, 0, navBottomPadding(context)),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SummaryCard(summary: summarize(all, s), now: now),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TodayOverviewCard(
                  todayCourses: todayCourses,
                  urgentTasksCount: urgentTasksCount,
                  dueCardsCount: dueCardsCount,
                  now: now,
                  onOpenCalendar: () => context.go('/calendar'),
                  onFilterUrgentTasks: () => notifier.setStatus(
                    all.overdue.isNotEmpty ? TaskStatusFilter.overdue : TaskStatusFilter.today,
                  ),
                  onStudyFlashcards: () => context.push('/flashcards/study'),
                ),
              ),
              const SizedBox(height: 12),
              FilterChipBar(
                groups: [
                  FilterChipGroup<TaskStatusFilter>(
                    selected: filter.status,
                    onSelected: notifier.setStatus,
                    options: [
                      FilterOption(TaskStatusFilter.all, s.all),
                      FilterOption(TaskStatusFilter.active, s.notDone),
                      FilterOption(TaskStatusFilter.today, s.today),
                      FilterOption(TaskStatusFilter.overdue, s.overdue),
                      FilterOption(TaskStatusFilter.done, s.done),
                    ],
                  ),
                  if (courses.isNotEmpty)
                    FilterChipGroup<String?>(
                      selected: filter.courseId,
                      onSelected: (id) => notifier.setCourse(id == filter.courseId ? null : id),
                      options: [
                        FilterOption(null, s.allCourses),
                        for (final c in courses) FilterOption(c.id, c.name, color: Color(c.color)),
                      ],
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (list.isEmpty) ...[
                      const SizedBox(height: 24),
                      Text(s.noTasks, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                    ] else if (g.isEmpty) ...[
                      const SizedBox(height: 32),
                      Text(s.noTasksMatch, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
                      Center(child: TextButton(onPressed: notifier.reset, child: Text(s.all))),
                    ],
                    for (final (label, items, dot) in [
                      (s.overdue, g.overdue, cc.red),
                      (s.today, g.today, cc.yellow),
                      (s.upcoming, g.upcoming, null),
                      (s.noDeadline, g.noDate, null),
                      (s.done, g.done, null),
                    ])
                      if (items.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SectionHeader(title: label, meta: s.taskCount(items.length), dot: dot),
                        const SizedBox(height: 10),
                        for (final t in items) _TaskTile(task: t, overdue: identical(items, g.overdue), now: now),
                      ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({required this.task, required this.overdue, required this.now});

  final Task task;
  final bool overdue;
  final DateTime now;

  void _snack(ScaffoldMessengerState m, String msg, {SnackBarAction? action}) {
    m
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), action: action, duration: const Duration(seconds: 4)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = task.courseId == null ? null : ref.watch(courseByIdProvider)[task.courseId];
    final ctrl = ref.read(tasksControllerProvider.notifier);
    final cc = context.cc;
    final s = context.s;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey(task.id),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(color: cc.red, borderRadius: BorderRadius.circular(18)),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: cc.onPrimary),
              const SizedBox(width: 6),
              Text(s.delete, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: cc.onPrimary)),
            ],
          ),
        ),
        onDismissed: (_) async {
          // Tile ini sudah dibuang setelah await, jadi ambil messenger sekarang.
          final messenger = ScaffoldMessenger.of(context);
          try {
            await ctrl.remove(task);
            _snack(
              messenger,
              s.taskDeleted,
              action: SnackBarAction(
                label: s.undo,
                onPressed: () async {
                  try {
                    await ctrl.restore(task);
                  } catch (_) {
                    _snack(messenger, s.restoreFailed);
                  }
                },
              ),
            );
          } catch (_) {
            _snack(messenger, s.deleteFailed);
          }
        },
        child: TaskCard(
          task: task,
          overdue: overdue,
          course: course,
          now: now,
          onTap: () => context.push('/tasks/${task.id}'),
          onToggle: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ctrl.toggle(task);
            } catch (_) {
              _snack(messenger, s.saveFailed);
            }
          },
          onToggleSubtask: (idx) async {
            final messenger = ScaffoldMessenger.of(context);
            final updated = [
              for (var i = 0; i < task.subtasks.length; i++)
                i == idx ? task.subtasks[i].copyWith(isDone: !task.subtasks[i].isDone) : task.subtasks[i],
            ];
            try {
              await ctrl.edit(task.id, task.toDraft(subtasks: updated));
            } catch (_) {
              _snack(messenger, s.saveFailed);
            }
          },
        ),
      ),
    );
  }
}