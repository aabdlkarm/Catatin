import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/filter_chips.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/domain/course.dart';
import '../../courses/ui/course_list_screen.dart';
import '../../courses/ui/courses_controller.dart';
import '../../flashcards/domain/flashcard.dart';
import '../../flashcards/ui/flashcards_controller.dart';
import '../../notes/ui/notes_controller.dart';
import '../../tasks/ui/task_card.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/search.dart';

/// Pencarian global + filter cepat jenis data dan mata kuliah.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialType});

  final SearchType? initialType;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _query = TextEditingController();
  late SearchType? _type = widget.initialType;
  String? _courseId;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _showCard(Flashcard f, Course? course) {
    final s = context.s;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.cc.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        final text = Theme.of(ctx).textTheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (course != null) ...[Text(course.name, style: text.bodySmall), const SizedBox(height: 6)],
                Text(f.front, style: text.titleLarge),
                const SizedBox(height: 16),
                Text(s.answer, style: text.labelSmall),
                const SizedBox(height: 4),
                Text(f.back, style: text.bodyMedium),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push(f.courseId == null ? '/flashcards/study' : '/flashcards/study?course=${f.courseId}');
                  },
                  child: Text(s.study),
                ),
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push('/flashcards/${f.id}');
                  },
                  child: Text(s.edit),
                ),
                                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.close)),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final coursesAsync = ref.watch(coursesControllerProvider);
    final courses = coursesAsync.value ?? const <Course>[];
    final byId = ref.watch(courseByIdProvider);
    final courseId = sanitizeCourseId(coursesAsync, _courseId);
    final now = ref.watch(clockProvider)();
    final results = search(
      query: _query.text,
      type: _type,
      courseId: courseId,
      tasks: ref.watch(tasksControllerProvider).value ?? const [],
      courses: courses,
      cards: ref.watch(flashcardsControllerProvider).value ?? const [],
      notes: ref.watch(notesControllerProvider).value ?? const [],
    );
    final idle = _query.text.trim().isEmpty && _type == null && courseId == null;

    Widget section(String title, int n, List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        SectionHeader(title: title, meta: s.resultCount(n)),
        const SizedBox(height: 10),
        for (final c in children) Padding(padding: const EdgeInsets.only(bottom: 10), child: c),
      ],
    );

    return Scaffold(
      appBar: AppTopBar.back(s.search),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              key: const ValueKey('search-field'),
              controller: _query,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: s.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: s.clearSearch,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(_query.clear),
                      ),
              ),
            ),
          ),
          FilterChipBar(
            groups: [
              FilterChipGroup<SearchType?>(
                selected: _type,
                onSelected: (t) => setState(() => _type = t),
                options: [
                  FilterOption(null, s.all),
                  FilterOption(SearchType.tasks, s.typeTasks),
                  FilterOption(SearchType.courses, s.typeCourses),
                  FilterOption(SearchType.cards, s.typeCards),
                  FilterOption(SearchType.notes, s.typeNotes),
                ],
              ),
              if (courses.isNotEmpty)
                FilterChipGroup<String?>(
                  selected: courseId,
                  onSelected: (id) => setState(() => _courseId = id),
                  options: [
                    FilterOption(null, s.allCourses),
                    for (final c in courses) FilterOption(c.id, c.name, color: Color(c.color)),
                  ],
                ),
            ],
          ),
          Expanded(
            child: idle
                ? EmptyState(icon: Icons.search_rounded, message: s.searchEmptyPrompt)
                : results.total == 0
                ? EmptyState(icon: Icons.search_off_rounded, message: s.searchNoResults)
                : ListView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + MediaQuery.viewPaddingOf(context).bottom),
                    children: [
                      if (results.tasks.isNotEmpty)
                        section(s.typeTasks, results.tasks.length, [
                          for (final h in results.tasks)
                            TaskCard(
                              task: h.task,
                              overdue: !h.task.isDone && h.task.dueAt != null && h.task.dueAt!.isBefore(now),
                              course: byId[h.task.courseId],
                              onTap: () => context.push('/tasks/${h.task.id}'),
                              onToggle: () => ref.read(tasksControllerProvider.notifier).toggle(h.task),
                            ),
                        ]),
                      if (results.courses.isNotEmpty)
                        section(s.typeCourses, results.courses.length, [
                          for (final h in results.courses)
                            _ResultRow(
                              tile: IconTile(icon: Icons.school_rounded, color: Color(h.course.color), size: 40),
                              title: h.course.name,
                              subtitle: courseSchedule(h.course, s),
                              onTap: () => context.push('/courses/${h.course.id}'),
                            ),
                        ]),
                      if (results.cards.isNotEmpty)
                        section(s.typeCards, results.cards.length, [
                          for (final h in results.cards)
                            _ResultRow(
                              tile: IconTile(icon: Icons.style_rounded, color: cc.blue, size: 40),
                              title: h.card.front,
                              subtitle: [?byId[h.card.courseId]?.name, h.card.back].join(' · '),
                              onTap: () => _showCard(h.card, byId[h.card.courseId]),
                            ),
                        ]),
                      if (results.notes.isNotEmpty)
                        section(s.typeNotes, results.notes.length, [
                          for (final h in results.notes)
                            _ResultRow(
                              tile: IconTile(icon: Icons.sticky_note_2_rounded, color: cc.pink, size: 40),
                              title: h.note.title,
                              subtitle: [
                                ?byId[h.note.courseId]?.name,
                                if (h.note.content.trim().isNotEmpty) h.note.content.trim(),
                              ].join(' · '),
                              onTap: () => context.push('/notes/${h.note.id}'),
                            ),
                        ]),
                      const SizedBox(height: 8),
                      Text(s.resultCount(results.total), textAlign: TextAlign.center, style: text.bodySmall),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.tile, required this.title, required this.subtitle, required this.onTap});

  final Widget tile;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          tile,
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.labelLarge),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: text.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
