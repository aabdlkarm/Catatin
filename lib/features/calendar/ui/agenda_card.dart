import 'dart:ui' show PathMetric;

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';
import '../../tasks/domain/task.dart';

/// Kartu agenda (UI-CAL-3) untuk matkul atau tugas.
class AgendaCard extends StatelessWidget {
  const AgendaCard.course(Course this.course, {super.key}) : task = null;

  const AgendaCard.task(Task this.task, {super.key}) : course = null;

  final Course? course;
  final Task? task;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final c = course;
    final t = task;
    final (IconTile tile, String title, String meta) = c != null
        ? (
            IconTile(icon: Icons.schedule_rounded, color: Color(c.color)),
            c.name,
            [
              '${formatMinute(c.startMinute)}–${formatMinute(c.endMinute)}',
              if (c.room != null) c.room!,
              if (c.lecturer != null) c.lecturer!,
            ].join(' · '),
          )
        : (
            IconTile(icon: Icons.checklist_rounded, color: cc.yellow),
            t!.title,
            '${s.task} · ${DateFormat('HH:mm').format(t.dueAt!)}',
          );

    final showAttendanceAlert = c != null && (c.isAbsenceLimitReached || c.isAttendanceWarning);

    return AppCard(
      onTap: () {
        if (c != null) {
          context.push('/courses/${c.id}');
        } else if (t != null) {
          context.push('/tasks/${t.id}');
        }
      },
      child: Row(
        children: [
          tile,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge!.copyWith(
                    decoration: t != null && t.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 2),
                Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
              ],
            ),
          ),
          if (showAttendanceAlert) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: ShapeDecoration(
                color: c.isAbsenceLimitReached ? cc.redSoft : cc.yellow.withValues(alpha: 0.16),
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 13,
                    color: c.isAbsenceLimitReached ? cc.red : cc.yellow,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    c.isAbsenceLimitReached ? s.attendanceLimit : s.attendanceWarning,
                    style: text.labelSmall!.copyWith(
                      color: c.isAbsenceLimitReached ? cc.red : cc.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu kosong bergaris putus-putus: "Tidak ada jadwal atau tugas."
class EmptyAgendaCard extends StatelessWidget {
  const EmptyAgendaCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return CustomPaint(
      painter: _DashedRRectPainter(color: cc.border, radius: 18),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            IconTile(icon: Icons.calendar_month_rounded, color: cc.primarySoft, iconColor: cc.primaryStrong, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.s.noAgenda,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: cc.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    const dash = 6.0, gap = 4.0;
    for (final PathMetric m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => old.color != color || old.radius != radius;
}