import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../../core/ui/error_retry.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../courses/domain/course.dart';
import '../../courses/ui/courses_controller.dart';
import '../../progress/ui/study_sessions_controller.dart';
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

  // Pencatatan sesi untuk ringkasan belajar.
  late final DateTime Function() _clock = ref.read(clockProvider);
  late final StudySessionsController _sessions = ref.read(studySessionsControllerProvider.notifier);
  late final DateTime _startedAt = _clock();
  final _seen = <String>{};
  final _flipped = <String>{};
  String? _currentId;

  static const _turn = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();
    // Paksa inisialisasi selagi `ref` masih boleh dipakai.
    _sessions;
    _startedAt;
  }

  @override
  void dispose() {
    _pages.dispose();
    // Simpan sesi tanpa menunggu; kegagalan menyimpan statistik tidak boleh
    // mengganggu pengguna.
    _sessions
        .record(
          courseId: widget.courseId,
          startedAt: _startedAt,
          endedAt: _clock(),
          cardsSeen: _seen.length,
          cardsFlipped: _flipped.length,
        )
        .catchError((Object _) {});
    super.dispose();
  }

  void _flip() => setState(() {
    _showBack = !_showBack;
    if (_showBack && _currentId != null) _flipped.add(_currentId!);
  });

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final cards = ref.watch(flashcardsControllerProvider);
    final byId = ref.watch(courseByIdProvider);
    final course = widget.courseId == null ? null : byId[widget.courseId];
    final s = context.s;
    return Scaffold(
      appBar: AppTopBar.back(course == null ? s.study : s.studyCourse(course.name)),
      body: cards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(flashcardsControllerProvider)),
        data: (all) {
          final list = all.where((f) => widget.courseId == null || f.courseId == widget.courseId).toList();
          if (list.isEmpty) return Center(child: Text(s.noCards));
          final i = _index.clamp(0, list.length - 1);
          _currentId = list[i].id;
          _seen.add(list[i].id);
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
                      tooltip: s.prevCard,
                      onPressed: i == 0 ? null : () => _pages.previousPage(duration: _turn, curve: Curves.easeOut),
                    ),
                    const SizedBox(width: 16),
                    _FlipButton(flipped: _showBack, onPressed: _flip),
                    const SizedBox(width: 16),
                    _RoundButton(
                      icon: Icons.chevron_right_rounded,
                      tooltip: s.nextCard,
                      onPressed: i == list.length - 1
                          ? null
                          : () => _pages.nextPage(duration: _turn, curve: Curves.easeOut),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  child: Text(s.swipeHint, style: text.bodySmall),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Kartu belajar radius 32 dengan animasi flip 3D sumbu-Y (UI-FC-4).
class _CardFace extends StatefulWidget {
  const _CardFace({
    required this.card,
    required this.course,
    required this.showBack,
    required this.onTap,
  });

  final Flashcard card;
  final Course? course;
  final bool showBack;
  final VoidCallback onTap;

  @override
  State<_CardFace> createState() => _CardFaceState();
}

class _CardFaceState extends State<_CardFace> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      value: widget.showBack ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant _CardFace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.card.id != widget.card.id) {
      _controller.value = widget.showBack ? 1.0 : 0.0;
    } else if (oldWidget.showBack != widget.showBack) {
      if (widget.showBack) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                final angle = _animation.value * math.pi;
                final isBack = angle > (math.pi / 2);
                final displayAngle = isBack ? angle - math.pi : angle;
                final scale = 1.0 - (0.05 * math.sin(angle));

                final fg = isBack ? cc.textPrimary : cc.onPrimary;
                final muted = isBack ? cc.textSecondary : cc.onPrimary.withValues(alpha: 0.8);

                final transform = Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(displayAngle)
                  ..scaleByDouble(scale, scale, 1.0, 1.0);

                return Transform(
                  alignment: Alignment.center,
                  transform: transform,
                  child: Container(
                    key: ValueKey('${widget.card.id}-$isBack'),
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: isBack ? null : cc.primaryGradient,
                      color: isBack ? cc.card : null,
                      borderRadius: BorderRadius.circular(32),
                      border: isBack ? Border.all(color: cc.primary, width: 2) : null,
                      boxShadow: [isBack ? cc.cardShadow : cc.floatingShadow],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(isBack ? context.s.backSide : context.s.front, style: text.labelSmall!.copyWith(color: muted)),
                            const SizedBox(width: 12),
                            const Spacer(),
                            if (widget.course != null)
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 180),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: ShapeDecoration(
                                    color: isBack ? cc.primarySoft : cc.pillOverlay,
                                    shape: const StadiumBorder(),
                                  ),
                                  child: Text(
                                    widget.course!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall!.copyWith(
                                      color: isBack ? cc.primaryStrong : cc.onPrimary,
                                    ),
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
                                isBack ? widget.card.back : widget.card.front,
                                textAlign: TextAlign.center,
                                style: text.titleLarge!.copyWith(color: fg),
                              ),
                            ),
                          ),
                        ),
                        Text(context.s.tapToFlip, style: text.bodySmall!.copyWith(color: muted)),
                      ],
                    ),
                  ),
                );
              },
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
  const _FlipButton({required this.flipped, required this.onPressed});

  final bool flipped;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final radius = BorderRadius.circular(26);
    return Tooltip(
      message: context.s.flip,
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
                  AnimatedRotation(
                    turns: flipped ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOutCubic,
                    child: Icon(Icons.flip_rounded, size: 20, color: cc.onPrimary),
                  ),
                  const SizedBox(width: 8),
                  Text(context.s.flip, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: cc.onPrimary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}