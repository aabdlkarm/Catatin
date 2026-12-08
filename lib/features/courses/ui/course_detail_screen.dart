import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../flashcards/ui/flashcards_controller.dart';
import '../../notes/domain/note.dart';
import '../../notes/ui/note_card.dart';
import '../../notes/ui/notes_controller.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/ui/task_card.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/course.dart';
import 'courses_controller.dart';

/// Halaman Hub Mata Kuliah: info jadwal, kontrol absensi, tugas, flashcard,
/// dan catatan yang terhubung ke satu mata kuliah.
class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final String courseId;

  Future<void> _deleteCourse(BuildContext context, WidgetRef ref) async {
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteCourseTitle,
      body: context.s.deleteCourseBody,
      confirmLabel: context.s.delete,
    );
    if (!ok) return;
    try {
      await ref.read(coursesControllerProvider.notifier).remove(courseId);
      if (context.mounted) Navigator.of(context).pop();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.deleteFailed)));
      }
    }
  }

  Future<void> _toggleNotePin(BuildContext context, WidgetRef ref, Note n) async {
    try {
      await ref.read(notesControllerProvider.notifier).edit(
        n.id,
        NoteDraft(
          title: n.title,
          content: n.content,
          courseId: n.courseId,
          attachments: n.attachments,
          pinned: !n.pinned,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.saveFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final coursesAsync = ref.watch(coursesControllerProvider);
    final course = coursesAsync.value?.where((c) => c.id == courseId).firstOrNull;

    if (course == null) {
      return Scaffold(
        appBar: AppTopBar.back(s.course),
        body: coursesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(coursesControllerProvider)),
          data: (_) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(s.courseNotFound, textAlign: TextAlign.center, style: text.bodyMedium),
            ),
          ),
        ),
      );
    }

    final now = ref.watch(clockProvider)();
    final courseCtrl = ref.read(coursesControllerProvider.notifier);
    final tasksCtrl = ref.read(tasksControllerProvider.notifier);

    final allTasks = ref.watch(tasksControllerProvider).value ?? const <Task>[];
    final courseTasks = allTasks.where((t) => t.courseId == courseId).toList()
      ..sort((a, b) {
        if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
        if (a.dueAt != null && b.dueAt != null) return a.dueAt!.compareTo(b.dueAt!);
        if (a.dueAt != null) return -1;
        if (b.dueAt != null) return 1;
        return b.createdAt.compareTo(a.createdAt);
      });
    final activeTaskCount = courseTasks.where((t) => !t.isDone).length;

    final allCards = ref.watch(flashcardsControllerProvider).value ?? const [];
    final courseCards = allCards.where((f) => f.courseId == courseId).toList();
    final dueCardsCount = courseCards.where((f) => f.isDue(now)).length;

    final allNotes = ref.watch(notesControllerProvider).value ?? const <Note>[];
    final courseNotes = allNotes.where((n) => n.courseId == courseId).toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

    void snack(String msg) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));

    return Scaffold(
      appBar: AppTopBar.back(
        s.course,
        actions: [
          TopBarAction(
            icon: Icons.edit_outlined,
            tooltip: s.editCourse,
            onPressed: () => context.push('/courses/${course.id}/edit'),
          ),
          TopBarAction(
            icon: Icons.delete_outline_rounded,
            tooltip: s.deleteCourse,
            color: cc.red,
            onPressed: () => _deleteCourse(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 32 + MediaQuery.viewPaddingOf(context).bottom),
        children: [
          _CourseHeroCard(
            course: course,
            onIncrementAbsence: () => courseCtrl.incrementAbsence(course.id),
            onDecrementAbsence: () => courseCtrl.decrementAbsence(course.id),
          ),
          const SizedBox(height: 24),

          // ---------- Flashcards ----------
          Row(
            children: [
              Expanded(
                child: SectionHeader(title: s.flashcards, meta: s.cardCount(courseCards.length)),
              ),
              _AddInlineButton(
                tooltip: s.addCard,
                onPressed: () => context.push('/flashcards/new'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppCard(
            onTap: courseCards.isEmpty ? () => context.push('/flashcards/new') : () => context.push('/flashcards/study?course=${course.id}'),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconTile(
                  icon: Icons.style_rounded,
                  color: cc.primarySoft,
                  iconColor: cc.primaryStrong,
                  size: 42,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        courseCards.isEmpty
                            ? s.noCardsForCourse
                            : dueCardsCount > 0
                            ? s.dueCards(dueCardsCount)
                            : s.studyCards(courseCards.length),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        courseCards.isEmpty ? s.addCard : s.tapToStart(course.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  courseCards.isEmpty ? Icons.add_rounded : Icons.play_arrow_rounded,
                  color: cc.primaryStrong,
                ),
              ],
            ),
          ),
          if (courseCards.isNotEmpty) ...[
            const SizedBox(height: 8),
            for (final f in courseCards.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  onTap: () => context.push('/flashcards/${f.id}'),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.front,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelLarge,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          f.back,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],

          const SizedBox(height: 20),

          // ---------- Tugas ----------
          Row(
            children: [
              Expanded(
                child: SectionHeader(title: s.navTasks, meta: s.taskCount(activeTaskCount)),
              ),
              _AddInlineButton(
                tooltip: s.addTask,
                onPressed: () => context.push('/tasks/new'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (courseTasks.isEmpty)
            _EmptySectionCard(message: s.noTasksForCourse)
          else
            for (final t in courseTasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TaskCard(
                  task: t,
                  overdue: !t.isDone && t.dueAt != null && t.dueAt!.isBefore(now),
                  course: course,
                  now: now,
                  onTap: () => context.push('/tasks/${t.id}'),
                  onToggle: () async {
                    try {
                      await tasksCtrl.toggle(t);
                    } catch (_) {
                      snack(s.saveFailed);
                    }
                  },
                  onToggleSubtask: (idx) async {
                    final updated = [
                      for (var i = 0; i < t.subtasks.length; i++)
                        i == idx ? t.subtasks[i].copyWith(isDone: !t.subtasks[i].isDone) : t.subtasks[i],
                    ];
                    try {
                      await tasksCtrl.edit(t.id, t.toDraft(subtasks: updated));
                    } catch (_) {
                      snack(s.saveFailed);
                    }
                  },
                ),
              ),

          const SizedBox(height: 20),

          // ---------- Catatan ----------
          Row(
            children: [
              Expanded(
                child: SectionHeader(title: s.notes, meta: '${courseNotes.length}'),
              ),
              _AddInlineButton(
                tooltip: s.addNote,
                onPressed: () => context.push('/notes/new'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (courseNotes.isEmpty)
            _EmptySectionCard(message: s.noNotesMatch)
          else
            for (final n in courseNotes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NoteCard(
                  note: n,
                  course: course,
                  now: now,
                  onTap: () => context.push('/notes/${n.id}'),
                  onTogglePin: () => _toggleNotePin(context, ref, n),
                ),
              ),
        ],
      ),
    );
  }
}

class _CourseHeroCard extends StatelessWidget {
  const _CourseHeroCard({
    required this.course,
    required this.onIncrementAbsence,
    required this.onDecrementAbsence,
  });

  final Course course;
  final VoidCallback onIncrementAbsence;
  final VoidCallback onDecrementAbsence;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final isDanger = course.isAbsenceLimitReached;
    final isWarning = course.isAttendanceWarning;
    final hasAbsences = course.absentCount > 0;

    final pillBg = isDanger
        ? cc.redSoft
        : isWarning
        ? cc.yellow.withValues(alpha: 0.16)
        : hasAbsences
        ? cc.primarySoft
        : cc.page;
    final pillFg = isDanger
        ? cc.red
        : isWarning
        ? cc.textPrimary
        : hasAbsences
        ? cc.primary
        : cc.textSecondary;
    final pillIconColor = isDanger
        ? cc.red
        : isWarning
        ? cc.yellow
        : pillFg;

    final baseLabel = s.absences(course.absentCount, course.maxAbsences);
    final absenceLabel = isDanger
        ? '$baseLabel · ${s.attendanceLimit}'
        : isWarning
        ? '$baseLabel · ${s.attendanceWarning}'
        : baseLabel;

    final scheduleText =
        '${s.dayNames[course.dayOfWeek - 1]} · ${formatMinute(course.startMinute)}–${formatMinute(course.endMinute)}';

    return AppCard(
      radius: 24,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color(course.color).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Color(course.color)),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name, style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text(scheduleText, style: text.bodyMedium!.copyWith(color: cc.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          if (course.room != null || course.lecturer != null) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                if (course.room != null)
                  _MetaItem(icon: Icons.meeting_room_outlined, text: course.room!),
                if (course.lecturer != null)
                  _MetaItem(icon: Icons.person_outline_rounded, text: course.lecturer!),
              ],
            ),
          ],
          Divider(color: cc.border, height: 24),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDanger || isWarning ? Icons.warning_amber_rounded : Icons.event_busy_rounded,
                        size: 14,
                        color: pillIconColor,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          absenceLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelSmall!.copyWith(color: pillFg, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _StepCircleButton(
                tooltip: s.decAbsence,
                icon: Icons.remove_rounded,
                onPressed: hasAbsences ? onDecrementAbsence : null,
              ),
              const SizedBox(width: 8),
              _StepCircleButton(
                tooltip: s.incAbsence,
                icon: Icons.add_rounded,
                filled: true,
                onPressed: onIncrementAbsence,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: cc.textSecondary),
        const SizedBox(width: 5),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _StepCircleButton extends StatelessWidget {
  const _StepCircleButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final enabled = onPressed != null;
    final bg = !enabled
        ? cc.page
        : filled
        ? cc.primary
        : cc.primarySoft;
    final fg = !enabled
        ? cc.textSecondary.withValues(alpha: 0.4)
        : filled
        ? cc.onPrimary
        : cc.primary;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: bg,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(icon, size: 17, color: fg),
          ),
        ),
      ),
    );
  }
}

class _AddInlineButton extends StatelessWidget {
  const _AddInlineButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: cc.primarySoft,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(Icons.add_rounded, size: 18, color: cc.primaryStrong),
          ),
        ),
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  const _EmptySectionCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(color: cc.textSecondary),
      ),
    );
  }
}