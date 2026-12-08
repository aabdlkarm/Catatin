import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/icon_tile.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/ui/courses_controller.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/flashcard.dart';
import 'flash_tile.dart';
import 'flashcards_controller.dart';
import 'study_hero.dart';

class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key});

  Future<void> _deleteSelected(BuildContext context, WidgetRef ref, Set<String> ids) async {
    if (ids.isEmpty) return;
    final ok = await showConfirmDialog(
      context,
      title: context.s.deleteCardsTitle(ids.length),
      body: context.s.deleteCardsBody,
      confirmLabel: context.s.delete,
    );
    if (!ok) return;
    try {
      await ref.read(flashcardsControllerProvider.notifier).removeMany(ids);
      ref.read(flashcardSelectionProvider.notifier).clear();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.deleteFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final cards = ref.watch(flashcardsControllerProvider);
    final coursesAsync = ref.watch(coursesControllerProvider);
    final courses = coursesAsync.value ?? const [];
    final tasks = ref.watch(tasksControllerProvider).value ?? const [];
    // Filter ke matkul yang sudah dihapus diperlakukan sebagai "Semua".
    final filter = sanitizeCourseId(coursesAsync, ref.watch(flashcardFilterProvider));
    final byId = ref.watch(courseByIdProvider);
    final allCards = cards.value ?? const <Flashcard>[];
    final visible = allCards.where((f) => filter == null || f.courseId == filter).toList();
    final visibleIds = visible.map((f) => f.id).toSet();
    final now = ref.watch(clockProvider)();

    // Gabungkan matkul jadwal besok + matkul yang punya Ujian/Kuis hari ini atau besok.
    final tomorrowDay = (now.weekday % 7) + 1;
    final targetCourseIds = {
      for (final c in courses)
        if (c.dayOfWeek == tomorrowDay) c.id,
      ...examEveCourseIdsFromTasks(tasks, now),
    };
    final examEveCards = allCards.where((f) => isExamEveCard(f, targetCourseIds, now)).toList();
    final examEveCourseIds = {for (final f in examEveCards) ?f.courseId};
    final examEveCourseNames = [
      for (final c in courses)
        if (examEveCourseIds.contains(c.id)) c.name,
    ];

    final selection = ref.watch(flashcardSelectionProvider);
    final selectedIds = selection.selectedIds.intersection(visibleIds);
    final isSelecting = selection.active;
    final allSelected = visible.isNotEmpty && selectedIds.length == visible.length;

    void study() => context.push(filter == null ? '/flashcards/study' : '/flashcards/study?course=$filter');

    void selectCourseFilter(String? courseId) {
      ref.read(flashcardSelectionProvider.notifier).clear();
      ref.read(flashcardFilterProvider.notifier).set(courseId);
    }

    Widget chip(String label, bool selected, VoidCallback onSelected) => ChoiceChip(
      label: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 200),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      labelStyle: text.labelLarge!.copyWith(color: selected ? cc.onPrimary : cc.primaryStrong),
    );

    return Scaffold(
      appBar: AppTopBar.title(
        s.flashcards,
        actions: [
          TopBarAction(icon: Icons.search_rounded, tooltip: s.search, onPressed: () => context.push('/search')),
          TopBarAction(
            icon: Icons.insights_rounded,
            tooltip: s.progressMenu,
            onPressed: () => context.push('/progress'),
          ),
        ],
      ),
      floatingActionButton: isSelecting
          ? null
          : AppFab(tooltip: s.addCard, onPressed: () => context.push('/flashcards/new')),
      body: cards.when(
        loading: () => const SkeletonList(),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(flashcardsControllerProvider)),
        data: (_) => Column(
          children: [
            if (courses.isNotEmpty)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    chip(s.all, filter == null, () => selectCourseFilter(null)),
                    for (final c in courses) ...[
                      const SizedBox(width: 8),
                      chip(c.name, filter == c.id, () => selectCourseFilter(c.id)),
                    ],
                  ],
                ),
              ),
            if (isSelecting)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cc.card,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: cc.border),
                    boxShadow: [cc.cardShadow],
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: s.cancelSelect,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => ref.read(flashcardSelectionProvider.notifier).clear(),
                        icon: Icon(Icons.close_rounded, color: cc.textPrimary),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          s.selectedCount(selectedIds.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelLarge!.copyWith(color: cc.textPrimary),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final notifier = ref.read(flashcardSelectionProvider.notifier);
                          if (allSelected) {
                            notifier.enter();
                          } else {
                            notifier.selectAll(visibleIds);
                          }
                        },
                        child: Text(
                          allSelected ? s.unselectAll : s.selectAll,
                          style: text.labelLarge!.copyWith(color: cc.primaryStrong),
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: cc.redSoft,
                          foregroundColor: cc.red,
                          disabledBackgroundColor: cc.border,
                          disabledForegroundColor: cc.textSecondary,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: selectedIds.isEmpty ? null : () => _deleteSelected(context, ref, selectedIds),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18),
                        label: Text(s.delete),
                      ),
                    ],
                  ),
                ),
              ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(icon: Icons.style_rounded, tileGradient: cc.primaryGradient, message: s.noCards)
                  : ListView(
                      padding: EdgeInsets.fromLTRB(20, 8, 20, navBottomPadding(context)),
                      children: [
                        if (!isSelecting) ...[
                          StudyHero(
                            count: visible.where((f) => f.isDue(now)).length,
                            courseName: filter == null ? null : byId[filter]?.name,
                            onTap: study,
                          ),
                          if (examEveCards.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            _ExamEveCard(
                              count: examEveCards.length,
                              courseNames: examEveCourseNames.join(', '),
                              onTap: () => context.push('/flashcards/study?mode=exam'),
                            ),
                          ],
                          const SizedBox(height: 24),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: SectionHeader(title: s.allCards, meta: s.cardCount(visible.length)),
                            ),
                            if (!isSelecting)
                              TextButton.icon(
                                onPressed: () => ref.read(flashcardSelectionProvider.notifier).enter(),
                                icon: Icon(Icons.checklist_rounded, size: 18, color: cc.primaryStrong),
                                label: Text(s.select, style: text.labelLarge!.copyWith(color: cc.primaryStrong)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        GridView(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            mainAxisExtent: 164,
                          ),
                          children: [
                            for (final f in visible)
                              FlashTile(
                                card: f,
                                course: f.courseId == null ? null : byId[f.courseId],
                                selectionMode: isSelecting,
                                selected: selectedIds.contains(f.id),
                                onTap: () {
                                  if (isSelecting) {
                                    ref.read(flashcardSelectionProvider.notifier).toggle(f.id);
                                  } else {
                                    context.push('/flashcards/${f.id}');
                                  }
                                },
                                onLongPress: () {
                                  final notifier = ref.read(flashcardSelectionProvider.notifier);
                                  if (isSelecting) {
                                    notifier.toggle(f.id);
                                  } else {
                                    notifier.enter(f.id);
                                  }
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          s.selectHint,
                          textAlign: TextAlign.center,
                          style: text.bodySmall,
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

class _ExamEveCard extends StatelessWidget {
  const _ExamEveCard({
    required this.count,
    required this.courseNames,
    required this.onTap,
  });

  final int count;
  final String courseNames;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final s = context.s;
    final radius = BorderRadius.circular(20);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cc.card,
        borderRadius: radius,
        border: Border.all(color: cc.yellow.withValues(alpha: 0.45)),
        boxShadow: [cc.cardShadow],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                IconTile(icon: Icons.bolt_rounded, color: cc.yellow, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.examEveTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge!.copyWith(color: cc.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.examEveSubtitle(count, courseNames),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded, color: cc.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}