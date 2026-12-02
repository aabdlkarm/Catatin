import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../domain/course.dart';
import 'courses_controller.dart';

String courseSchedule(Course c) => [
  '${dayNames[c.dayOfWeek - 1]} · ${formatMinute(c.startMinute)}–${formatMinute(c.endMinute)}',
  if (c.room != null) c.room!,
].join(' · ');

class CourseListScreen extends ConsumerWidget {
  const CourseListScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Course c) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Hapus mata kuliah?',
      body: 'Tugas, flashcard, dan catatan terkait tidak ikut terhapus.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await ref.read(coursesControllerProvider.notifier).remove(c.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus. Coba lagi.')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesControllerProvider);
    final ctrl = ref.read(coursesControllerProvider.notifier);
    return Scaffold(
      appBar: AppTopBar.back('Mata Kuliah'),
      floatingActionButton: AppFab(
        tooltip: 'Tambah mata kuliah',
        aboveNav: false,
        onPressed: () => context.push('/courses/new'),
      ),
      body: courses.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(coursesControllerProvider)),
        data: (list) => list.isEmpty
            ? const EmptyState(icon: Icons.school_rounded, message: 'Belum ada mata kuliah.')
            : ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          children: [
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _CourseRow(
                  course: c,
                  onEdit: () => context.push('/courses/${c.id}'),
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

/// Kartu matkul sesuai Figma (CourseRow + Chip pill absensi Foundations).
class _CourseRow extends StatelessWidget {
  const _CourseRow({
    required this.course,
    required this.onEdit,
    required this.onDelete,
    required this.onIncrementAbsence,
    required this.onDecrementAbsence,
  });

  final Course course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onIncrementAbsence;
  final VoidCallback onDecrementAbsence;

  // Token Catatin — Foundations (Swatches.png)
  static const _primary100 = Color(0xFFECE8FF);
  static const _bgPage = Color(0xFFF7F5FF);
  static const _accentRed = Color(0xFFC93432);
  static const _dangerBg = Color(0xFFFDECEC);

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final max = course.maxAbsences;
    final isDanger = max != null && course.absentCount >= max;
    final hasAbsences = course.absentCount > 0;

    final pillBg = isDanger
        ? _dangerBg
        : hasAbsences
        ? _primary100
        : _bgPage;
    final pillFg = isDanger
        ? _accentRed
        : hasAbsences
        ? cc.primary
        : cc.textSecondary;
    final absenceLabel = max != null
        ? 'Tidak masuk · ${course.absentCount}/$max'
        : 'Tidak masuk · ${course.absentCount}x';

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      onTap: onEdit,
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
                    Text(courseSchedule(course), maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Ubah',
                icon: Icon(Icons.edit_outlined, color: cc.textSecondary),
                onPressed: onEdit,
              ),
              IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline_rounded, color: _accentRed),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.only(left: 28, right: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: pillBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_busy_rounded, size: 14, color: pillFg),
                      const SizedBox(width: 6),
                      Text(
                        absenceLabel,
                        style: text.labelSmall!.copyWith(
                          color: pillFg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _AbsenceStepButton(
                  tooltip: 'Kurangi tidak masuk',
                  icon: Icons.remove_rounded,
                  onPressed: hasAbsences ? onDecrementAbsence : null,
                ),
                const SizedBox(width: 8),
                _AbsenceStepButton(
                  tooltip: 'Tambah tidak masuk',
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

  static const _primary100 = Color(0xFFECE8FF);
  static const _bgPage = Color(0xFFF7F5FF);

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final enabled = onPressed != null;
    final bg = !enabled
        ? _bgPage
        : filled
        ? cc.primary
        : _primary100;
    final fg = !enabled
        ? cc.textSecondary.withValues(alpha: 0.4)
        : filled
        ? Colors.white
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