import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../domain/task_groups.dart';

/// Contoh: `HARI INI · SENIN, 23 NOV`.
String summaryOverline(DateTime now, [S? strings]) {
  final s = strings ?? S.current;
  return '${s.todayUpper} · ${DateFormat('EEEE, d MMM', s.dateLocale).format(now).toUpperCase()}';
}

/// Kartu ringkasan gradien radius 24 (UI-TASK-2).
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.summary, required this.now});

  final TaskSummary summary;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: cc.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [cc.floatingShadow],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            summaryOverline(now, context.s),
            style: text.labelSmall!.copyWith(color: cc.onPrimary.withValues(alpha: 0.8)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(summary.headline, style: text.headlineSmall!.copyWith(color: cc.onPrimary)),
          if (summary.pills.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in summary.pills)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: ShapeDecoration(color: cc.pillOverlay, shape: const StadiumBorder()),
                    child: Text(p, style: text.bodySmall!.copyWith(color: cc.onPrimary)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
