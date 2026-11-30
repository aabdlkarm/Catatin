import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/ui/error_retry.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/domain/course.dart';
import '../../courses/ui/courses_controller.dart';
import '../domain/flashcard.dart';
import 'flashcards_controller.dart';

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key, this.courseId});

  final String? courseId;

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  final _pages = PageController();
  int _index = 0;
  bool _showBack = false;

  static const _turn = Duration(milliseconds: 300);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _flip() => setState(() => _showBack = !_showBack);

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final cards = ref.watch(flashcardsControllerProvider);
    final byId = ref.watch(courseByIdProvider);
    final course = widget.courseId == null ? null : byId[widget.courseId];
    return Scaffold(
      appBar: AppTopBar.back(course == null ? 'Belajar' : 'Belajar · ${course.name}'),
      body: cards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(flashcardsControllerProvider)),
        data: (all) {
          final list = all.where((f) => widget.courseId == null || f.courseId == widget.courseId).toList();
          if (list.isEmpty) return const Center(child: Text('Belum ada kartu.'));
          final i = _index.clamp(0, list.length - 1);
          return SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          key: const ValueKey('study-progress'),
                          value: (i + 1) / list.length,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                          color: cc.primary,
                          backgroundColor: cc.primarySoft,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('${i + 1} / ${list.length}', style: text.labelLarge),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: list.length,
                    onPageChanged: (p) => setState(() {
                      _index = p;
                      _showBack = false;
                    }),
                    itemBuilder: (context, p) => _CardFace(
                      card: list[p],
                      course: list[p].courseId == null ? null : byId[list[p].courseId],
                      showBack: p == i && _showBack,
                      onTap: _flip,
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _RoundButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: 'Kartu sebelumnya',
                      onPressed: i == 0 ? null : () => _pages.previousPage(duration: _turn, curve: Curves.easeOut),
                    ),
                    const SizedBox(width: 16),
                    _FlipButton(onPressed: _flip),
                    const SizedBox(width: 16),
                    _RoundButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: 'Kartu berikutnya',
                      onPressed: i == list.length - 1
                          ? null
                          : () => _pages.nextPage(duration: _turn, curve: Curves.easeOut),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Text('‹  Geser untuk kartu lain  ›', style: text.bodySmall),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Kartu belajar radius 32 (UI-FC-4): depan gradien, belakang putih + border.
class _CardFace extends StatelessWidget {
  const _CardFace({required this.card, required this.course, required this.showBack, required this.onTap});

  final Flashcard card;
  final Course? course;
  final bool showBack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final fg = showBack ? cc.textPrimary : cc.onPrimary;
    final muted = showBack ? cc.textSecondary : cc.onPrimary.withValues(alpha: 0.8);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Container(
                key: ValueKey(showBack),
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: showBack ? null : cc.primaryGradient,
                  color: showBack ? cc.card : null,
                  borderRadius: BorderRadius.circular(32),
                  border: showBack ? Border.all(color: cc.primary, width: 2) : null,
                  boxShadow: [showBack ? cc.cardShadow : cc.floatingShadow],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(showBack ? 'BELAKANG' : 'DEPAN', style: text.labelSmall!.copyWith(color: muted)),
                        const SizedBox(width: 12),
                        const Spacer(),
                        if (course != null)
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 180),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: ShapeDecoration(
                                color: showBack ? cc.primarySoft : cc.pillOverlay,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                course!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodySmall!.copyWith(color: showBack ? cc.primaryStrong : cc.onPrimary),
                              ),
                            ),
                          ),
                      ],
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            showBack ? card.back : card.front,
                            textAlign: TextAlign.center,
                            style: text.titleLarge!.copyWith(color: fg),
                          ),
                        ),
                      ),
                    ),
                    Text('Ketuk untuk membalik', style: text.bodySmall!.copyWith(color: muted)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Tooltip(
      message: tooltip,
      child: Opacity(
        opacity: onPressed == null ? 0.45 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(color: cc.card, shape: BoxShape.circle, boxShadow: [cc.cardShadow]),
          child: Material(
            type: MaterialType.transparency,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox.square(dimension: 52, child: Icon(icon, color: cc.textPrimary)),
            ),
          ),
        ),
      ),
    );
  }
}

class _FlipButton extends StatelessWidget {
  const _FlipButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final radius = BorderRadius.circular(26);
    return Tooltip(
      message: 'Balik',
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: cc.primaryGradient, borderRadius: radius, boxShadow: [cc.floatingShadow]),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.flip_rounded, size: 20, color: cc.onPrimary),
                  const SizedBox(width: 8),
                  Text('Balik', style: Theme.of(context).textTheme.labelLarge!.copyWith(color: cc.onPrimary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
