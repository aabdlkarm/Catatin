import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../domain/course.dart';
import 'courses_controller.dart';

String courseSchedule(Course c, [S? strings]) => [
  '${(strings ?? S.current).dayNames[c.dayOfWeek - 1]} · ${formatMinute(c.startMinute)}–${formatMinute(c.endMinute)}',
  if (c.room != null) c.room!,
].join(' · ');

class CourseListScreen extends ConsumerWidget {
  const CourseListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Course c) async {
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteCourseTitle,
      body: context.s.deleteCourseBody,
      confirmLabel: context.s.delete,
    );
    if (!ok) return;
    try {
      await ref.read(coursesControllerProvider.notifier).remove(c.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.deleteFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesControllerProvider);
    final ctrl = ref.read(coursesControllerProvider.notifier);
    return Scaffold(
      appBar: AppTopBar.back(context.s.courses),
      floatingActionButton: AppFab(
        tooltip: context.s.addCourse,
        aboveNav: false,
        onPressed: () => context.push('/courses/new'),
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(coursesControllerProvider)),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.school_rounded, message: context.s.noCourses)
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                children: [
                  for (final c in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _CourseRow(
                        course: c,
                        onOpenHub: () => context.push('/courses/${c.id}'),
                        onEdit: () => context.push('/courses/${c.id}/edit'),
                        onDelete: () => _delete(context, ref, c),
                        onIncrementAbsence: () => ctrl.incrementAbsence(c.id),
                        onDecrementAbsence: () => ctrl.decrementAbsence(c.id),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Kartu matkul sesuai Figma (CourseRow + Chip pill absensi Foundations + Attendance Guard).
class _CourseRow extends StatelessWidget {
  const _CourseRow({
    required this.course,
    required this.onOpenHub,
    required this.onEdit,
    required this.onDelete,
    required this.onIncrementAbsence,
    required this.onDecrementAbsence,
  });

  final Course course;
  final VoidCallback onOpenHub;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onIncrementAbsence;
  final VoidCallback onDecrementAbsence;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final max = course.maxAbsences;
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

    final s = context.s;
    final baseLabel = s.absences(course.absentCount, max);
    final absenceLabel = isDanger
        ? '$baseLabel · ${s.attendanceLimit}'
        : isWarning
        ? '$baseLabel · ${s.attendanceWarning}'
        : baseLabel;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      onTap: onOpenHub,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Color(course.color)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.labelLarge),
                    const SizedBox(height: 2),
                    Text(courseSchedule(course, s), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: s.edit,
                icon: Icon(Icons.edit_outlined, color: cc.textSecondary),
                onPressed: onEdit,
              ),
              IconButton(
                tooltip: s.delete,
                icon: Icon(Icons.delete_outline_rounded, color: cc.red),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 28, right: 8),
            child: Row(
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
                            style: text.labelSmall!.copyWith(
                              color: pillFg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _AbsenceStepButton(
                  tooltip: s.decAbsence,
                  icon: Icons.remove_rounded,
                  onPressed: hasAbsences ? onDecrementAbsence : null,
                ),
                const SizedBox(width: 8),
                _AbsenceStepButton(
                  tooltip: s.incAbsence,
                  icon: Icons.add_rounded,
                  filled: true,
                  onPressed: onIncrementAbsence,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AbsenceStepButton extends StatelessWidget {
  const _AbsenceStepButton({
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