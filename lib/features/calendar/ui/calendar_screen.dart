import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/domain/course.dart';
import '../../courses/ui/courses_controller.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/calendar_entries.dart';
import 'agenda_card.dart';
import 'calendar_card.dart';
import '../../../core/l10n/strings.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _selected;
  late DateTime _focused;
  bool _weekMode = false;

  @override
  void initState() {
    super.initState();
    _selected = dateOnly(ref.read(clockProvider)());
    _focused = _selected;
  }

  void _shift(int dir) => setState(() {
    _focused = _weekMode
        ? DateTime(_focused.year, _focused.month, _focused.day + 7 * dir)
        : DateTime(_focused.year, _focused.month + dir, 1);
  });

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesControllerProvider);
    final tasks = ref.watch(tasksControllerProvider);
    final s = context.s;
    return Scaffold(
      appBar: AppTopBar.title(
        s.calendar,
        actions: [
          TopBarAction(
            icon: Icons.format_list_bulleted_rounded,
            tooltip: s.courseList,
            onPressed: () => context.push('/calendar/courses'),
          ),
        ],
      ),
      floatingActionButton: AppFab(
        tooltip: s.addCourse,
        onPressed: () => context.push('/calendar/courses/new'),
      ),
      body: (courses.hasError || tasks.hasError)
          ? ErrorRetry(
              onRetry: () {
                ref.invalidate(coursesControllerProvider);
                ref.invalidate(tasksControllerProvider);
              },
            )
          : (courses.isLoading && !courses.hasValue) || (tasks.isLoading && !tasks.hasValue)
          ? const Center(child: CircularProgressIndicator())
          : _body(context, courses.value ?? const [], tasks.value ?? const []),
    );
  }

  Widget _body(BuildContext context, List<Course> courses, List<Task> tasks) {
    final entries = entriesForDay(_selected, courses, tasks);
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, navBottomPadding(context)),
      children: [
        CalendarCard(
          focused: _focused,
          selected: _selected,
          today: dateOnly(ref.watch(clockProvider)()),
          weekMode: _weekMode,
          courses: courses,
          tasks: tasks,
          onSelect: (d) => setState(() {
            _selected = d;
            _focused = d;
          }),
          onShift: _shift,
          onWeekMode: (week) => setState(() => _weekMode = week),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: DateFormat('EEEE, d MMMM', context.s.dateLocale).format(_selected),
          meta: context.s.agendaCount(entries.length),
        ),
        const SizedBox(height: 10),
        if (entries.isEmpty) const EmptyAgendaCard(),
        for (final e in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: switch (e) {
              CourseEntry(:final course) => AgendaCard.course(course),
              TaskEntry(:final task) => AgendaCard.task(task),
            },
          ),
      ],
    );
  }
}
