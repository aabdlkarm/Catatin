import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';

/// CMP-3: kartu putih, radius 18, `cardShadow`, padding 14.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
    this.onTap,
    this.onLongPress,
    this.color,
    this.gradient,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? cc.card) : null,
        gradient: gradient,
        borderRadius: shape,
        boxShadow: [cc.cardShadow],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
