import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';
import '../domain/task.dart';
import '../../../core/l10n/strings.dart';

/// Kartu tugas (UI-TASK-4): strip warna matkul, checkbox bulat, judul, meta.
class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, required this.overdue, this.course, required this.onToggle, this.onTap});

  final Task task;
  final bool overdue;
  final Course? course;
  final VoidCallback onToggle;

  /// Membuka form ubah tugas.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final meta = [if (course != null) course!.name, if (task.dueAt != null) formatDue(task.dueAt!)].join(' · ');
    return Opacity(
      opacity: task.isDone ? 0.55 : 1,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: course == null ? cc.border : Color(course!.color),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _RoundCheck(key: ValueKey('check-${task.id}'), checked: task.isDone, onTap: onToggle),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge!.copyWith(decoration: task.isDone ? TextDecoration.lineThrough : null),
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(color: overdue ? cc.red : cc.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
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
