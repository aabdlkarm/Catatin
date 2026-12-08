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
import '../domain/srs.dart';
import 'flashcards_controller.dart';

/// Mode belajar flashcard.
///
/// Mode ulang (bawaan): hanya kartu yang jatuh tempo, diurutkan dari yang
/// paling lama menunggu lalu kartu baru. Setelah dibalik, kartu dinilai
/// Lupa / Ragu / Ingat dan jadwal berikutnya disimpan. Kartu yang dinilai
/// Lupa diulang lagi di akhir sesi.
///
/// Mode Review H-1 ([examEve]): kartu lemah (Lupa/Ragu) dan jatuh tempo
/// khusus mata kuliah yang jadwalnya jatuh besok.
///
/// Mode latihan: semua kartu, tanpa penilaian; jadwal tidak berubah.
class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key, this.courseId, this.practice = false, this.examEve = false});

  final String? courseId;
  final bool practice;
  final bool examEve;

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  final _pages = PageController();
  int _index = 0;
  bool _showBack = false;
  late bool _practice = widget.practice;

  /// Urutan id kartu sesi ini; dibuat sekali saat data pertama termuat.
  List<String>? _queue;
  final _graded = <String>{};
  bool _grading = false;
  bool _finished = false;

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

  List<String> _buildQueue(List<Flashcard> list, DateTime now) {
    if (_practice) return [for (final f in list) f.id];
    if (widget.examEve) {
      final indexed = [for (final (i, f) in list.indexed) (i, f)];
      indexed.sort((a, b) {
        final lapsesCmp = b.$2.schedule.lapses.compareTo(a.$2.schedule.lapses);
        if (lapsesCmp != 0) return lapsesCmp;
        final easeCmp = a.$2.schedule.ease.compareTo(b.$2.schedule.ease);
        if (easeCmp != 0) return easeCmp;
        final dueCmp = compareDue(a.$2.schedule, b.$2.schedule);
        return dueCmp != 0 ? dueCmp : a.$1.compareTo(b.$1);
      });
      return [for (final (_, f) in indexed) f.id];
    }
    final due = [
      for (final (i, f) in list.indexed)
        if (f.isDue(now)) (i, f),
    ];
    // Urutan stabil: jadwal dulu, lalu urutan daftar.
    due.sort((a, b) {
      final c = compareDue(a.$2.schedule, b.$2.schedule);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return [for (final (_, f) in due) f.id];
  }

  void _startPractice() => setState(() {
    _practice = true;
    _queue = null;
    _index = 0;
    _showBack = false;
    _finished = false;
  });

  Future<void> _grade(Flashcard card, ReviewGrade grade) async {
    if (_grading) return;
    _grading = true;
    try {
      await ref.read(flashcardsControllerProvider.notifier).review(card, grade);
    } catch (_) {
      _grading = false;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.s.saveFailed)));
      }
      return;
    }
    if (!mounted) return;
    final queue = _queue!;
    final last = _index >= queue.length - 1;
    setState(() {
      _graded.add(card.id);
      // Kartu yang terlupa diulang lagi sebelum sesi selesai.
      if (grade == ReviewGrade.again) queue.add(card.id);
      if (last && grade != ReviewGrade.again) _finished = true;
    });
    if (!_finished) {
      // Tunggu PageView membangun ulang dengan jumlah halaman baru.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages.hasClients) _pages.nextPage(duration: _turn, curve: Curves.easeOut);
      });
    }
    _grading = false;
  }

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final cards = ref.watch(flashcardsControllerProvider);
    final byId = ref.watch(courseByIdProvider);
    final course = widget.courseId == null ? null : byId[widget.courseId];
    final s = context.s;
    final title = widget.examEve
        ? s.examEveReview
        : course == null
        ? s.study
        : s.studyCourse(course.name);
    return Scaffold(
      appBar: AppTopBar.back(title),
      body: cards.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ErrorRetry(onRetry: () => ref.invalidate(flashcardsControllerProvider)),
        data: (all) {
          final now = _clock();
          final tomorrowDay = (now.weekday % 7) + 1;
          final tomorrowCourseIds = {
            for (final c in byId.values)
              if (c.dayOfWeek == tomorrowDay) c.id,
          };
          final list = widget.examEve
              ? all.where((f) => isExamEveCard(f, tomorrowCourseIds, now)).toList()
              : all.where((f) => widget.courseId == null || f.courseId == widget.courseId).toList();
          if (list.isEmpty) return Center(child: Text(s.noCards));
          _queue ??= _buildQueue(list, now);
          if (_finished) {
            return _EndView(
              icon: Icons.celebration_rounded,
              title: s.sessionDone,
              body: s.sessionDoneBody(_graded.length),
              primaryLabel: s.finish,
              onPrimary: () => Navigator.of(context).maybePop(),
            );
          }
          final cardById = {for (final f in list) f.id: f};
          final queue = [for (final id in _queue!) ?cardById[id]];
          if (queue.isEmpty) {
            final upcoming = list.map((f) => f.schedule.dueAt).nonNulls.toList()..sort();
            return _EndView(
              icon: Icons.task_alt_rounded,
              title: s.allCaughtUp,
              body: s.allCaughtUpBody,
              detail: upcoming.isEmpty ? null : s.nextDue(formatDue(upcoming.first)),
              primaryLabel: s.practiceAll,
              onPrimary: _startPractice,
            );
          }
          final i = _index.clamp(0, queue.length - 1);
          final current = queue[i];
          _currentId = current.id;
          _seen.add(current.id);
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
                          value: (i + 1) / queue.length,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                          color: cc.primary,
                          backgroundColor: cc.primarySoft,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('${i + 1} / ${queue.length}', style: text.labelLarge),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: queue.length,
                    onPageChanged: (p) => setState(() {
                      _index = p;
                      _showBack = false;
                    }),
                    itemBuilder: (context, p) => _CardFace(
                      // Kartu yang diulang muncul lagi di halaman lain: kunci per halaman.
                      key: ValueKey('page-$p'),
                      card: queue[p],
                      course: queue[p].courseId == null ? null : byId[queue[p].courseId],
                      showBack: p == i && _showBack,
                      onTap: _flip,
                    ),
                  ),
                ),
                // Tinggi tetap agar kartu tidak bergeser saat tombol nilai muncul.
                SizedBox(
                  height: 68,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: _practice
                        ? Center(child: Text(s.practiceHint, textAlign: TextAlign.center, style: text.bodySmall))
                        : _showBack
                        ? _GradeBar(card: current, now: now, onGrade: (g) => _grade(current, g))
                        : Center(child: Text(s.gradePrompt, textAlign: TextAlign.center, style: text.bodySmall)),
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
                      onPressed: i == queue.length - 1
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

/// Tiga tombol nilai; label kecil menunjukkan kapan kartu muncul lagi.
class _GradeBar extends StatelessWidget {
  const _GradeBar({required this.card, required this.now, required this.onGrade});

  final Flashcard card;
  final DateTime now;
  final ValueChanged<ReviewGrade> onGrade;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final s = context.s;
    String after(ReviewGrade g) =>
        g == ReviewGrade.again ? s.relearnSoon : s.intervalDays(card.schedule.review(g, now).intervalDays);
    Widget button(ReviewGrade g, String label, Color fg, Color bg) => Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          key: ValueKey('grade-${g.name}'),
          style: FilledButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            padding: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => onGrade(g),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: fg)),
              Text(after(g), style: Theme.of(context).textTheme.bodySmall!.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
    return Row(
      children: [
        button(ReviewGrade.again, s.gradeAgain, cc.red, cc.redSoft),
        button(ReviewGrade.hard, s.gradeHard, cc.primaryStrong, cc.primarySoft),
        button(ReviewGrade.good, s.gradeGood, cc.onPrimary, cc.primary),
      ],
    );
  }
}

/// Tampilan akhir: sesi selesai, atau tidak ada kartu yang jatuh tempo.
class _EndView extends StatelessWidget {
  const _EndView({
    required this.icon,
    required this.title,
    required this.body,
    this.detail,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? detail;
  final String primaryLabel;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(gradient: cc.primaryGradient, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: cc.onPrimary),
            ),
            const SizedBox(height: 20),
            Text(title, textAlign: TextAlign.center, style: text.titleLarge),
            const SizedBox(height: 8),
            Text(body, textAlign: TextAlign.center, style: text.bodyMedium),
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(detail!, textAlign: TextAlign.center, style: text.bodySmall),
            ],
            const SizedBox(height: 24),
            FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
          ],
        ),
      ),
    );
  }
}

/// Kartu belajar radius 32 dengan animasi flip 3D sumbu-Y (UI-FC-4).
class _CardFace extends StatefulWidget {
  const _CardFace({
    super.key,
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