import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_card.dart';
import 'app_fab.dart';
import 'theme/catatin_colors.dart';

/// CMP-9: lingkaran `primarySoft` 148 berisi tile gradien 80 (miring), lalu pesan.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.message, this.tileGradient, this.tileColor});

  final IconData icon;
  final String message;
  final Gradient? tileGradient;
  final Color? tileColor;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 148,
              height: 148,
              decoration: BoxDecoration(color: cc.primarySoft, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Transform.rotate(
                angle: -8 * math.pi / 180,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: tileColor == null ? (tileGradient ?? cc.primaryGradient) : null,
                    color: tileColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [cc.floatingShadow],
                  ),
                  child: Icon(icon, size: 36, color: cc.onPrimary),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}

/// CMP-10: kartu putih berisi blok `primarySoft`, pengganti spinner di daftar.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 5, this.hero = false});

  final int count;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final soft = context.cc.primarySoft;
    Widget block(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(8)),
    );

    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20, 8, 20, navBottomPadding(context, withFab: false)),
      children: [
        if (hero) ...[
          Container(
            height: 132,
            decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(24)),
          ),
          const SizedBox(height: 24),
        ],
        for (var i = 0; i < count; i++) ...[
          AppCard(
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(14)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [block(double.infinity, 14), const SizedBox(height: 8), block(120, 10)],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
