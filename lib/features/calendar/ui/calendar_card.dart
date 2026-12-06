import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';
import '../../tasks/domain/task.dart';
import '../domain/calendar_entries.dart';
import '../../../core/l10n/strings.dart';

String dayKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Kartu kalender putih radius 24 (UI-CAL-1/2).
class CalendarCard extends StatelessWidget {
  const CalendarCard({
    super.key,
    required this.focused,
    required this.selected,
    required this.today,
    required this.weekMode,
    required this.courses,
    required this.tasks,
    required this.onSelect,
    required this.onShift,
    required this.onWeekMode,
  });

  final DateTime focused;
  final DateTime selected;
  final DateTime today;
  final bool weekMode;
  final List<Course> courses;
  final List<Task> tasks;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<int> onShift;
  final ValueChanged<bool> onWeekMode;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final days = weekMode ? weekDays(focused) : monthGridDays(focused);
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(color: cc.card, borderRadius: BorderRadius.circular(24), boxShadow: [cc.cardShadow]),
      child: Column(
        children: [
          // Satu baris bila lebar; di layar sempit toggle turun ke baris kedua.
          LayoutBuilder(
            builder: (context, box) {
              final nav = Row(
                children: [
                  IconButton(
                    tooltip: weekMode ? s.prevWeek : s.prevMonth,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_left_rounded),
                    onPressed: () => onShift(-1),
                  ),
                  Flexible(
                    child: Text(
                      DateFormat('MMMM y', s.dateLocale).format(focused),
                      style: text.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    tooltip: weekMode ? s.nextWeek : s.nextMonth,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_right_rounded),
                    onPressed: () => onShift(1),
                  ),
                ],
              );
              final toggle = Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _ModeToggle(weekMode: weekMode, onChanged: onWeekMode),
              );
              if (box.maxWidth < 320) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    nav,
                    Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(fit: BoxFit.scaleDown, child: toggle),
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: nav),
                  toggle,
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final n in s.dayShort)
                Expanded(
                  child: Center(child: Text(n, style: text.labelSmall)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var w = 0; w < days.length ~/ 7; w++)
            Row(
              children: [
                for (final d in days.sublist(w * 7, w * 7 + 7))
                  Expanded(
                    child: _DayCell(
                      day: d,
                      selected: d == selected,
                      today: d == today,
                      outside: !weekMode && d.month != focused.month,
                      markers: dayMarkers(d, courses, tasks),
                      onTap: () => onSelect(d),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Toggle "Bulan | Minggu" dalam pil `primarySoft`.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.weekMode, required this.onChanged});

  final bool weekMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    Widget chip(String label, bool week) {
      final selected = weekMode == week;
      return ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onChanged(week),
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        backgroundColor: cc.primarySoft,
        selectedColor: cc.primary,
        labelStyle: text.bodySmall!.copyWith(
          color: selected ? cc.onPrimary : cc.primaryStrong,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    return DecoratedBox(
      decoration: ShapeDecoration(color: cc.primarySoft, shape: const StadiumBorder()),
      child: Row(mainAxisSize: MainAxisSize.min, children: [chip(context.s.month, false), chip(context.s.week, true)]),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.today,
    required this.outside,
    required this.markers,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool today;
  final bool outside;
  final List<int> markers;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final Color fg = selected
        ? cc.onPrimary
        : outside
        ? cc.textSecondary.withValues(alpha: 0.45)
        : cc.textPrimary;
    return InkResponse(
      key: ValueKey('day-${dayKey(day)}'),
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: selected ? cc.primaryGradient : null,
                color: !selected && today ? cc.primarySoft : null,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${day.day}',
                  style: Theme.of(context).textTheme.labelLarge!
                      .copyWith(color: fg, fontWeight: selected || today ? FontWeight.w700 : FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 3),
            SizedBox(
              height: 5,
              child: markers.isEmpty
                  ? null
                  : Row(
                      key: ValueKey('dot-${dayKey(day)}'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < markers.length; i++)
                          Container(
                            width: 5,
                            height: 5,
                            margin: EdgeInsets.only(left: i == 0 ? 0 : 2),
                            decoration: BoxDecoration(shape: BoxShape.circle, color: Color(markers[i])),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
