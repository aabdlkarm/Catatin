import 'package:material_ui/material_ui.dart';

import '../../../core/ui/theme/catatin_colors.dart';
import '../../courses/domain/course.dart';
import '../domain/flashcard.dart';

/// Tile kartu 164 px, radius 22, berwarna matkul (UI-FC-3).
class FlashTile extends StatelessWidget {
  const FlashTile({
    super.key,
    required this.card,
    this.course,
    required this.onLongPress,
    required this.onTap,
    this.selectionMode = false,
    this.selected = false,
  });

  final Flashcard card;
  final Course? course;
  final VoidCallback onLongPress;
  final VoidCallback onTap;
  final bool selectionMode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final argb = course?.color ?? cc.primary.toARGB32();
    final fg = Color(foregroundOn(argb));
    final radius = BorderRadius.circular(22);
    return SizedBox(
      height: 164,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: selected ? Border.all(color: cc.ink, width: 2.5) : null,
        ),
        child: Material(
          color: Color(argb),
          borderRadius: radius,
          shadowColor: cc.cardShadow.color,
          elevation: 0,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(color: cc.ink, borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.style_rounded, size: 18, color: cc.onPrimary),
                      ),
                      const Spacer(),
                      if (selectionMode)
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: selected ? cc.ink : cc.card.withValues(alpha: 0.35),
                            shape: BoxShape.circle,
                            border: Border.all(color: selected ? cc.ink : fg, width: 1.8),
                          ),
                          child: selected ? Icon(Icons.check_rounded, size: 16, color: cc.onPrimary) : null,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Text(
                      card.front,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge!.copyWith(color: fg),
                    ),
                  ),
                  if (course != null)
                    Text(
                      course!.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall!.copyWith(color: fg.withValues(alpha: 0.8)),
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