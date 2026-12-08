import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/filter_chips.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../auth/domain/auth_repository.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/note.dart';
import 'note_card.dart';
import 'notes_controller.dart';

/// Filter matkul cepat di daftar catatan (null = semua).
class NoteCourseFilter extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(currentUserIdProvider);
    return null;
  }

  void set(String? id) => state = id;
}

final noteCourseFilterProvider = NotifierProvider<NoteCourseFilter, String?>(NoteCourseFilter.new);

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  Future<void> _togglePin(BuildContext context, WidgetRef ref, Note n) async {
    try {
      await ref.read(notesControllerProvider.notifier).edit(
        n.id,
        NoteDraft(
          title: n.title,
          content: n.content,
          courseId: n.courseId,
          attachments: n.attachments,
          pinned: !n.pinned,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.saveFailed)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final s = context.s;
    final notes = ref.watch(notesControllerProvider);
    final coursesAsync = ref.watch(coursesControllerProvider);
    final courses = coursesAsync.value ?? const [];
    final filter = sanitizeCourseId(coursesAsync, ref.watch(noteCourseFilterProvider));
    final byId = ref.watch(courseByIdProvider);
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppTopBar.title(
        s.notes,
        actions: [
          TopBarAction(
            icon: Icons.search_rounded,
            tooltip: s.search,
            onPressed: () => context.push('/search?type=notes'),
          ),
        ],
      ),
      floatingActionButton: AppFab(tooltip: s.addNote, onPressed: () => context.push('/notes/new')),
      body: notes.when(
        loading: () => const SkeletonList(),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(notesControllerProvider)),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(icon: Icons.sticky_note_2_rounded, tileColor: cc.pink, message: s.noNotes);
          }
          final visible = (filter == null ? [...list] : list.where((n) => n.courseId == filter).toList())
            ..sort((a, b) {
              if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
              return 0;
            });
          return Column(
            children: [
              if (courses.isNotEmpty)
                FilterChipBar(
                  groups: [
                    FilterChipGroup<String?>(
                      selected: filter,
                      onSelected: (id) => ref.read(noteCourseFilterProvider.notifier).set(id),
                      options: [
                        FilterOption(null, s.all),
                        for (final c in courses) FilterOption(c.id, c.name, color: Color(c.color)),
                      ],
                    ),
                  ],
                ),
              Expanded(
                child: visible.isEmpty
                    ? EmptyState(icon: Icons.sticky_note_2_rounded, tileColor: cc.pink, message: s.noNotesMatch)
                    : ListView(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, navBottomPadding(context)),
                        children: [
                          for (final n in visible)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: NoteCard(
                                note: n,
                                course: n.courseId == null ? null : byId[n.courseId],
                                now: now,
                                onTap: () => context.push('/notes/${n.id}'),
                                onTogglePin: () => _togglePin(context, ref, n),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}