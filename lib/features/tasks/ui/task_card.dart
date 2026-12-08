import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';
import '../domain/task.dart';

/// Kartu tugas (UI-TASK-4): strip warna matkul, checkbox bulat, judul,
/// badge Ujian/Kuis (hitung mundur), meta, dan checklist sub-tugas interaktif.
class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.overdue,
    this.course,
    this.now,
    required this.onToggle,
    this.onToggleSubtask,
    this.onTap,
  });

  final Task task;
  final bool overdue;
  final Course? course;
  final DateTime? now;
  final VoidCallback onToggle;
  final ValueChanged<int>? onToggleSubtask;

  /// Membuka form ubah tugas.
  final VoidCallback? onTap;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  late bool _expanded = widget.task.subtasks.length <= 4;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final task = widget.task;
    final course = widget.course;
    final refNow = widget.now ?? DateTime.now();
    final examDays = task.examDaysLeft(refNow);
    final hasSubtasks = task.subtasks.isNotEmpty;
    final doneSubtasks = task.subtasks.where((e) => e.isDone).length;

    final meta = [
      if (course != null) course.name,
      if (task.dueAt != null) formatDue(task.dueAt!),
    ].join(' · ');

    return Opacity(
      opacity: task.isDone ? 0.55 : 1,
      child: AppCard(
        onTap: widget.onTap,
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 40,
                  decoration: BoxDecoration(
                    color: course == null ? cc.border : Color(course.color),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                _RoundCheck(key: ValueKey('check-${task.id}'), checked: task.isDone, onTap: widget.onToggle),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (task.isExam) ...[
                        _ExamBadge(
                          label: examDays == null ? s.examTag : s.examCountdown(examDays),
                          urgent: examDays != null && examDays <= 1 && !task.isDone,
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge!.copyWith(decoration: task.isDone ? TextDecoration.lineThrough : null),
                      ),
                      if (meta.isNotEmpty || hasSubtasks) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (meta.isNotEmpty)
                              Flexible(
                                child: Text(
                                  meta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall!.copyWith(color: widget.overdue ? cc.red : cc.textSecondary),
                                ),
                              ),
                            if (meta.isNotEmpty && hasSubtasks)
                              Text(' · ', style: text.bodySmall!.copyWith(color: cc.textSecondary)),
                            if (hasSubtasks)
                              Text(
                                s.subtaskProgress(doneSubtasks, task.subtasks.length),
                                style: text.bodySmall!.copyWith(
                                  color: doneSubtasks == task.subtasks.length ? cc.primaryStrong : cc.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                if (hasSubtasks)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: Icon(
                      _expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                      color: cc.textSecondary,
                    ),
                  ),
              ],
            ),
            if (hasSubtasks && _expanded) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 52, right: 4, bottom: 2),
                child: Column(
                  children: [
                    for (var i = 0; i < task.subtasks.length; i++)
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: widget.onToggleSubtask == null ? null : () => widget.onToggleSubtask!(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(
                                task.subtasks[i].isDone
                                    ? Icons.check_box_rounded
                                    : Icons.check_box_outline_blank_rounded,
                                size: 18,
                                color: task.subtasks[i].isDone ? cc.primary : cc.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  task.subtasks[i].title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.bodySmall!.copyWith(
                                    decoration: task.subtasks[i].isDone ? TextDecoration.lineThrough : null,
                                    color: task.subtasks[i].isDone ? cc.textSecondary : cc.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExamBadge extends StatelessWidget {
  const _ExamBadge({required this.label, required this.urgent});

  final String label;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: ShapeDecoration(
        color: urgent ? cc.redSoft : cc.yellow.withValues(alpha: 0.18),
        shape: const StadiumBorder(),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.quiz_rounded, size: 12, color: urgent ? cc.red : cc.yellow),
          const SizedBox(width: 4),
          Text(
            label,
            style: text.labelSmall!.copyWith(
              color: urgent ? cc.red : cc.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Checkbox bulat 24 dengan target sentuh 48.
class _RoundCheck extends StatelessWidget {
  const _RoundCheck({super.key, required this.checked, required this.onTap});

  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Tooltip(
      message: checked ? context.s.markNotDone : context.s.markDone,
      child: Semantics(
        checked: checked,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: checked ? cc.primary : cc.card,
                  border: Border.all(color: checked ? cc.primary : cc.border, width: 2),
                ),
                child: checked ? Icon(Icons.check_rounded, size: 16, color: cc.onPrimary) : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}