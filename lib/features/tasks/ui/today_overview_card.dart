import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';

/// Ringkasan "Hari Ini" di halaman utama: jadwal kelas hari ini, status
/// sedang berlangsung/berikutnya, peringatan absensi, serta pintasan tugas
/// aktif dan flashcard jatuh tempo.
class TodayOverviewCard extends StatelessWidget {
  const TodayOverviewCard({
    super.key,
    required this.todayCourses,
    required this.urgentTasksCount,
    required this.dueCardsCount,
    required this.now,
    required this.onOpenCalendar,
    required this.onFilterUrgentTasks,
    required this.onStudyFlashcards,
  });

  final List<Course> todayCourses;
  final int urgentTasksCount;
  final int dueCardsCount;
  final DateTime now;
  final VoidCallback onOpenCalendar;
  final VoidCallback onFilterUrgentTasks;
  final VoidCallback onStudyFlashcards;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final nowMinutes = now.hour * 60 + now.minute;

    Course? nextCourse;
    for (final c in todayCourses) {
      if (nowMinutes < c.startMinute) {
        nextCourse = c;
        break;
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(
                icon: Icons.today_rounded,
                color: cc.primarySoft,
                iconColor: cc.primaryStrong,
                size: 36,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  s.todayOverview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onOpenCalendar,
                child: Text(
                  s.calendar,
                  style: text.labelMedium!.copyWith(color: cc.primaryStrong),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (todayCourses.isEmpty)
            Text(
              s.noClassesToday,
              style: text.bodySmall!.copyWith(color: cc.textSecondary),
            )
          else
            Column(
              children: [
                for (var idx = 0; idx < todayCourses.length; idx++) ...[
                  if (idx > 0) const SizedBox(height: 8),
                  _TodayCourseRow(
                    course: todayCourses[idx],
                    isOngoing: nowMinutes >= todayCourses[idx].startMinute &&
                        nowMinutes < todayCourses[idx].endMinute,
                    isNext: nextCourse?.id == todayCourses[idx].id,
                    onTap: onOpenCalendar,
                  ),
                ],
              ],
            ),
          if (urgentTasksCount > 0 || dueCardsCount > 0) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (urgentTasksCount > 0)
                  _QuickPill(
                    icon: Icons.checklist_rounded,
                    label: s.urgentTasksPill(urgentTasksCount),
                    bg: cc.yellow.withValues(alpha: 0.16),
                    fg: cc.textPrimary,
                    iconColor: cc.yellow,
                    onTap: onFilterUrgentTasks,
                  ),
                if (dueCardsCount > 0)
                  _QuickPill(
                    icon: Icons.style_rounded,
                    label: s.dueFlashcardsPill(dueCardsCount),
                    bg: cc.primarySoft,
                    fg: cc.primaryStrong,
                    iconColor: cc.primaryStrong,
                    onTap: onStudyFlashcards,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TodayCourseRow extends StatelessWidget {
  const _TodayCourseRow({
    required this.course,
    required this.isOngoing,
    required this.isNext,
    required this.onTap,
  });

  final Course course;
  final bool isOngoing;
  final bool isNext;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final timeRange = '${formatMinute(course.startMinute)}–${formatMinute(course.endMinute)}';
    final meta = [timeRange, if (course.room != null) course.room!].join(' · ');

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Color(course.color)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge,
                  ),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
                ],
              ),
            ),
            if (course.isAbsenceLimitReached || course.isAttendanceWarning) ...[
              const SizedBox(width: 6),
              Tooltip(
                message: course.isAbsenceLimitReached ? s.attendanceLimit : s.attendanceWarning,
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: course.isAbsenceLimitReached ? cc.red : cc.yellow,
                ),
              ),
            ],
            if (isOngoing || isNext) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: ShapeDecoration(
                  color: isOngoing ? cc.primary : cc.primarySoft,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  isOngoing ? s.classOngoing : s.nextClassLabel,
                  style: text.labelSmall!.copyWith(
                    color: isOngoing ? cc.onPrimary : cc.primaryStrong,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickPill extends StatelessWidget {
  const _QuickPill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: bg,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: text.labelSmall!.copyWith(color: fg, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}