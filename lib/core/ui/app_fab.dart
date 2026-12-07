import 'package:material_ui/material_ui.dart';

import 'theme/catatin_colors.dart';

/// Ruang bawah agar konten/FAB tidak tertutup nav mengambang.
const double kNavClearance = 100;

/// Jarak antara tepi atas nav mengambang dan tepi bawah FAB.
const double kFabGap = 16;

/// Tinggi area nav mengambang dari bawah layar, termasuk inset sistem
/// (sama dengan `SafeArea` + `kNavClearance` di HomeShell). Inset dibaca dari
/// [View] karena Scaffold menghapus padding bawah untuk body & FAB di bawahnya.
double navAreaHeight(BuildContext context) =>
    kNavClearance + MediaQueryData.fromView(View.of(context)).padding.bottom;

/// Padding bawah untuk daftar di tab utama: nav (+ FAB bila ada), supaya
/// item terakhir tidak tertutup nav/FAB saat digulir ke paling bawah.
double navBottomPadding(BuildContext context, {bool withFab = true}) =>
    navAreaHeight(context) + (withFab ? 56 + kFabGap + 16 : 16);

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
    // Scaffold tab menaruh FAB 16 dari bawah layar; tepi atas nav ada di
    // `navAreaHeight - 12` (padding atas nav di HomeShell). Geser naik
    // selisihnya + [kFabGap] agar FAB duduk rapi tepat di atas nav.
    return Padding(
      padding: EdgeInsets.only(bottom: aboveNav ? navAreaHeight(context) - 12 - 16 + kFabGap : 0),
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