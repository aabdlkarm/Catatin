import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_fab.dart';
import '../../../core/ui/confirm_dialog.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/section_header.dart';
import '../../../core/ui/states.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/flashcard.dart';
import 'flash_tile.dart';
import 'flashcards_controller.dart';
import 'study_hero.dart';

class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, Flashcard f) async {
    final front = f.front.length > 120 ? '${f.front.substring(0, 120)}…' : f.front;
    final ok = await showConfirmDialog(context, title: 'Hapus kartu?', body: front, confirmLabel: 'Hapus');
    if (!ok) return;
    try {
      await ref.read(flashcardsControllerProvider.notifier).remove(f.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus. Coba lagi.')));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final cards = ref.watch(flashcardsControllerProvider);
    final coursesAsync = ref.watch(coursesControllerProvider);
    final courses = coursesAsync.value ?? const [];
    // Filter ke matkul yang sudah dihapus diperlakukan sebagai "Semua".
    final filter = sanitizeCourseId(coursesAsync, ref.watch(flashcardFilterProvider));
    final byId = ref.watch(courseByIdProvider);
    final visible = (cards.value ?? const <Flashcard>[]).where((f) => filter == null || f.courseId == filter).toList();
    void study() => context.push(filter == null ? '/flashcards/study' : '/flashcards/study?course=$filter');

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
      appBar: AppTopBar.title('Flashcard'),
      floatingActionButton: AppFab(tooltip: 'Tambah kartu', onPressed: () => context.push('/flashcards/new')),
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
                    chip('Semua', filter == null, () => ref.read(flashcardFilterProvider.notifier).set(null)),
                    for (final c in courses) ...[
                      const SizedBox(width: 8),
                      chip(c.name, filter == c.id, () => ref.read(flashcardFilterProvider.notifier).set(c.id)),
                    ],
                  ],
                ),
              ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(icon: Icons.style_rounded, tileGradient: cc.blueGradient, message: 'Belum ada kartu.')
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, kNavClearance + 64),
                      children: [
                        StudyHero(
                          count: visible.length,
                          courseName: filter == null ? null : byId[filter]?.name,
                          onTap: study,
                        ),
                        const SizedBox(height: 24),
                        SectionHeader(title: 'Semua kartu', meta: '${visible.length} kartu'),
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
                                onTap: study,
                                onLongPress: () => _delete(context, ref, f),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text('Tahan kartu untuk menghapus.', textAlign: TextAlign.center, style: text.bodySmall),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
