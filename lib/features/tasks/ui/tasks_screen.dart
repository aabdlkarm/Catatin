import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../profile/ui/profile_controller.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/task.dart';
import '../domain/task_groups.dart';
import 'summary_card.dart';
import 'task_card.dart';
import 'tasks_controller.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final tasks = ref.watch(tasksControllerProvider);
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
              TopBarAction(
                icon: Icons.calendar_month_rounded,
                tooltip: 'Kalender',
                onPressed: () => context.go('/calendar'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: AppFab(tooltip: 'Tambah tugas', onPressed: () => context.push('/tasks/new')),
      body: tasks.when(
        loading: () => const SkeletonList(hero: true),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(tasksControllerProvider)),
        data: (list) {
          final now = ref.watch(clockProvider)();
          final g = groupTasks(list, now);
          if (g.isEmpty) {
            return EmptyState(
              icon: Icons.checklist_rounded,
              tileGradient: cc.primaryGradient,
              message: 'Belum ada tugas. Tekan + untuk menambah.',
            );
          }
          return ListView(
            // Ruang untuk nav mengambang + FAB di atasnya.
            padding: const EdgeInsets.fromLTRB(20, 8, 20, kNavClearance + 64),
            children: [
              SummaryCard(summary: summarize(g), now: now),
              for (final (label, items, dot) in [
                ('Terlambat', g.overdue, cc.red),
                ('Hari ini', g.today, cc.yellow),
                ('Akan datang', g.upcoming, null),
                ('Tanpa deadline', g.noDate, null),
                ('Selesai', g.done, null),
              ])
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeader(title: label, meta: '${items.length} tugas', dot: dot),
                  const SizedBox(height: 10),
                  for (final t in items) _TaskTile(task: t, overdue: identical(items, g.overdue)),
                ],
            ],
          );
        },
      ),
    );
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({required this.task, required this.overdue});

  final Task task;
  final bool overdue;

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
              Text('Hapus', style: Theme.of(context).textTheme.labelLarge!.copyWith(color: cc.onPrimary)),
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
              'Tugas dihapus',
              action: SnackBarAction(
                label: 'Urungkan',
                onPressed: () async {
                  try {
                    await ctrl.restore(task);
                  } catch (_) {
                    _snack(messenger, 'Gagal mengembalikan tugas.');
                  }
                },
              ),
            );
          } catch (_) {
            _snack(messenger, 'Gagal menghapus. Coba lagi.');
          }
        },
        child: TaskCard(
          task: task,
          overdue: overdue,
          course: course,
          onToggle: () async {
            final messenger = ScaffoldMessenger.of(context);
            try {
              await ctrl.toggle(task);
            } catch (_) {
              _snack(messenger, 'Gagal menyimpan. Coba lagi.');
            }
          },
        ),
      ),
    );
  }
}
