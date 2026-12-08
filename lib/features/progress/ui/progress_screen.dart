import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/ui/courses_controller.dart';
import '../../flashcards/ui/flashcards_controller.dart';
import '../../notes/ui/notes_controller.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/learning_summary.dart';
import 'study_sessions_controller.dart';

/// Ringkasan proses belajar: streak, aktivitas 7 hari, progres tugas, dan per matkul.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final sources = [
      ref.watch(tasksControllerProvider),
      ref.watch(coursesControllerProvider),
      ref.watch(flashcardsControllerProvider),
      ref.watch(notesControllerProvider),
      ref.watch(studySessionsControllerProvider),
    ];
    final Widget body;
    if (sources.any((a) => a.hasError)) {
      body = ErrorRetry(
        onRetry: () => ref
          ..invalidate(tasksControllerProvider)
          ..invalidate(coursesControllerProvider)
          ..invalidate(flashcardsControllerProvider)
          ..invalidate(notesControllerProvider)
          ..invalidate(studySessionsControllerProvider),
      );
    } else if (sources.any((a) => !a.hasValue)) {
      body = const SkeletonList(hero: true, count: 3);
    } else {
      final summary = buildLearningSummary(
        now: ref.watch(clockProvider)(),
        tasks: ref.watch(tasksControllerProvider).requireValue,
        courses: ref.watch(coursesControllerProvider).requireValue,
        cards: ref.watch(flashcardsControllerProvider).requireValue,
        notes: ref.watch(notesControllerProvider).requireValue,
        sessions: ref.watch(studySessionsControllerProvider).requireValue,
      );
      body = summary.isEmpty
          ? EmptyState(icon: Icons.insights_rounded, message: s.progressEmpty)
          : _SummaryList(summary: summary);
    }
    return Scaffold(appBar: AppTopBar.back(s.progress), body: body);
  }
}

class _SummaryList extends StatelessWidget {
  const _SummaryList({required this.summary});

  final LearningSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final cc = context.cc;
    final sum = summary;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + MediaQuery.viewPaddingOf(context).bottom),
      children: [
        _StreakHero(summary: sum),
        const SizedBox(height: 24),
        SectionHeader(title: s.thisWeek),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.style_rounded,
                  color: cc.blue,
                  value: sum.cardsThisWeek,
                  label: s.cardsStudied,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.timer_outlined,
                  color: cc.primary,
                  value: sum.minutesThisWeek,
                  label: s.studyMinutes,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.school_rounded,
                  color: cc.pink,
                  value: sum.sessionsThisWeek,
                  label: s.studySessions,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.task_alt_rounded,
                  color: cc.yellow,
                  value: sum.tasksDoneThisWeek,
                  label: s.tasksCompleted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _WeekChart(summary: sum),
        const SizedBox(height: 24),
        SectionHeader(title: s.taskProgress),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: _ProgressRow(
            ratio: sum.taskRatio,
            label: s.tasksDoneOf(sum.tasksDone, sum.tasksTotal),
            color: cc.primary,
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(title: s.overviewTotals),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Row(
            children: [
              _Total(value: sum.tasksTotal, label: s.totalTasks),
              _Total(value: sum.cardsTotal, label: s.totalCards),
              _Total(value: sum.notesTotal, label: s.totalNotes),
              _Total(value: sum.coursesTotal, label: s.totalCourses),
            ],
          ),
        ),
        if (sum.courses.isNotEmpty) ...[
          const SizedBox(height: 24),
          SectionHeader(title: s.perCourse, meta: '${sum.courses.length}'),
          const SizedBox(height: 10),
          for (final c in sum.courses) ...[_CourseCard(progress: c), const SizedBox(height: 10)],
        ],
      ],
    );
  }
}

class _StreakHero extends StatelessWidget {
  const _StreakHero({required this.summary});

  final LearningSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final n = summary.streakDays;
    final hint = n == 0
        ? s.streakHintZero
        : summary.activeToday
        ? s.streakHintDone
        : s.streakHintKeep;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: cc.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [cc.floatingShadow],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.streakLabel, style: text.labelSmall!.copyWith(color: cc.onPrimary.withValues(alpha: 0.8))),
                const SizedBox(height: 6),
                Text(
                  n == 0 ? s.streakZero : s.streakDays(n),
                  key: const ValueKey('streak-headline'),
                  style: text.headlineSmall!.copyWith(color: cc.onPrimary),
                ),
                const SizedBox(height: 6),
                Text(hint, style: text.bodySmall!.copyWith(color: cc.onPrimary.withValues(alpha: 0.85))),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: cc.pillOverlay, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_rounded, color: cc.yellow, size: 26),
                Text('$n', style: text.labelLarge!.copyWith(color: cc.onPrimary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.color, required this.value, required this.label});

  final IconData icon;
  final Color color;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconTile(icon: icon, color: color, size: 34),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$value', style: text.titleLarge),
              Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

/// Diagram batang sederhana: kartu yang dipelajari per hari, 7 hari terakhir.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.summary});

  final LearningSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final values = summary.cardsPerDay;
    final max = values.fold(0, (a, b) => a > b ? a : b);
    const barArea = 96.0;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.cardsPerDay, style: text.labelLarge),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Semantics(
                    label: '${s.dayShort[summary.days[i].weekday - 1]}: ${values[i]}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Text(values[i] == 0 ? '' : '${values[i]}', style: text.bodySmall),
                        const SizedBox(height: 4),
                        Container(
                          width: 18,
                          height: max == 0 ? 4 : 4 + (barArea - 4) * values[i] / max,
                          decoration: BoxDecoration(
                            gradient: values[i] == 0 ? null : cc.primaryGradient,
                            color: values[i] == 0 ? cc.primarySoft : null,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.dayShort[summary.days[i].weekday - 1],
                          style: text.labelSmall!.copyWith(
                            color: i == values.length - 1 ? cc.primaryStrong : cc.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.ratio, required this.label, required this.color});

  final double ratio;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: text.bodyMedium)),
            const SizedBox(width: 8),
            Text('${(ratio * 100).round()}%', style: text.labelLarge!.copyWith(color: cc.primaryStrong)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: ratio,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: color,
          backgroundColor: cc.primarySoft,
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        children: [
          Text('$value', style: text.titleLarge),
          const SizedBox(height: 2),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.progress});

  final CourseProgress progress;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final p = progress;
    final c = p.course;
    final danger = p.absenceLimitReached;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: Color(c.color), shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.labelLarge),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: ShapeDecoration(color: danger ? cc.redSoft : cc.primarySoft, shape: const StadiumBorder()),
                child: Text(
                  s.absences(c.absentCount, c.maxAbsences),
                  style: text.labelSmall!.copyWith(color: danger ? cc.red : cc.primaryStrong),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ProgressRow(ratio: p.taskRatio, label: s.tasksDoneOf(p.tasksDone, p.tasksTotal), color: Color(c.color)),
          const SizedBox(height: 10),
          Text(s.courseStats(p.cards, p.studySessions, p.notes), style: text.bodySmall),
          if (danger) ...[
            const SizedBox(height: 6),
            Text(s.attendanceLimit, style: text.bodySmall!.copyWith(color: cc.red)),
          ],
        ],
      ),
    );
  }
}