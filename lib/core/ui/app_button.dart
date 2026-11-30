import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';

enum AppButtonVariant { primary, secondary, danger }

/// CMP-4: tombol tinggi 52, lebar penuh, radius 16.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(16);

    final (Color fg, BoxDecoration deco) = switch (variant) {
      AppButtonVariant.primary => (
        cc.onPrimary,
        BoxDecoration(gradient: cc.primaryGradient, borderRadius: radius, boxShadow: [cc.floatingShadow]),
      ),
      AppButtonVariant.secondary => (
        cc.textPrimary,
        BoxDecoration(
          color: cc.card,
          borderRadius: radius,
          border: Border.all(color: cc.border),
        ),
      ),
      AppButtonVariant.danger => (
        cc.red,
        BoxDecoration(
          color: cc.card,
          borderRadius: radius,
          border: Border.all(color: cc.red),
        ),
      ),
    };

    final lead = loading
        ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
        : icon;

    return Opacity(
      opacity: onPressed == null && !loading ? 0.45 : 1,
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: DecoratedBox(
          decoration: deco,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: enabled ? onPressed : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (lead != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(color: fg, size: 20),
                        child: lead,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(color: fg),
                      ),
                    ),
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
