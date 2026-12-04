import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';

/// Ruang bawah agar konten/FAB tidak tertutup nav mengambang.
const double kNavClearance = 100;

/// CMP-13: 56×56, radius 18, gradien + `floatingShadow`, ikon plus putih.
class AppFab extends StatelessWidget {
  const AppFab({super.key, required this.tooltip, required this.onPressed, this.aboveNav = true});

  final String tooltip;
  final VoidCallback onPressed;
  final bool aboveNav;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final radius = BorderRadius.circular(18);
    final rawInset = MediaQuery.viewPaddingOf(context).bottom;
    final bottomInset = rawInset > 48 ? rawInset : 48.0;
    return Padding(
      padding: EdgeInsets.only(bottom: aboveNav ? bottomInset + kNavClearance - 4 : 0),
      child: Tooltip(
        message: tooltip,
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: cc.primaryGradient, borderRadius: radius, boxShadow: [cc.floatingShadow]),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: SizedBox.square(dimension: 56, child: Icon(Icons.add, color: cc.onPrimary, size: 28)),
            ),
          ),
        ),
      ),
    );
  }
}