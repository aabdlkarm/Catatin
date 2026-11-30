import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/ui/app_fab.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/ui/courses_controller.dart';
import 'note_card.dart';
import 'notes_controller.dart';

class NotesScreen extends ConsumerWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final notes = ref.watch(notesControllerProvider);
    final byId = ref.watch(courseByIdProvider);
    final now = ref.watch(clockProvider)();
    return Scaffold(
      appBar: AppTopBar.title('Notes'),
      floatingActionButton: AppFab(tooltip: 'Tambah catatan', onPressed: () => context.push('/notes/new')),
      body: notes.when(
        loading: () => const SkeletonList(),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(notesControllerProvider)),
        data: (list) => list.isEmpty
            ? EmptyState(icon: Icons.sticky_note_2_rounded, tileColor: cc.pink, message: 'Belum ada catatan.')
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, kNavClearance + 64),
                children: [
                  for (final n in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NoteCard(
                        note: n,
                        course: n.courseId == null ? null : byId[n.courseId],
                        now: now,
                        onTap: () => context.push('/notes/${n.id}'),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
