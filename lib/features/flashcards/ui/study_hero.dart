import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/l10n/strings.dart';

/// Kartu hero untuk membuka mode belajar (UI-FC-2). Warnanya mengikuti
/// aksen tema (`primaryGradient`), sama seperti hero profil.
/// [count] = jumlah kartu yang jatuh tempo; 0 berarti semua sudah diulang.
class StudyHero extends StatelessWidget {
  const StudyHero({super.key, required this.count, this.courseName, required this.onTap});

  final int count;
  final String? courseName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(24);
    final s = context.s;
    return Tooltip(
      message: s.study,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: cc.primaryGradient, borderRadius: radius, boxShadow: [cc.floatingShadow]),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.studyMode,
                          style: text.labelSmall!.copyWith(color: cc.onPrimary.withValues(alpha: 0.8)),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          count > 0 ? s.studyCards(count) : s.allCaughtUp,
                          style: text.titleLarge!.copyWith(color: cc.onPrimary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.tapToStart(courseName ?? s.allCourses),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall!.copyWith(color: cc.onPrimary.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(color: cc.card, shape: BoxShape.circle),
                    child: Icon(Icons.play_arrow_rounded, size: 30, color: cc.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
