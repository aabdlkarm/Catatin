import 'package:catatin_app/core/ui/icon_tile.dart';
import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:catatin_app/core/ui/theme/catatin_colors.dart';
import 'package:catatin_app/features/flashcards/ui/study_hero.dart';
import 'package:catatin_app/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const white = Color(0xFFFFFFFF);

  test('latar yang sudah gelap tidak diubah', () {
    const dark = Color(0xFF5B3FD9);
    expect(backgroundForWhite(dark), dark);
  });

  // Semua warna kotak menu profil, di setiap aksen dan mode.
  for (final accent in AppAccent.values) {
    for (final b in Brightness.values) {
      test('ikon putih profil terbaca: ${accent.name} $b', () {
        final c = CatatinColors.from(accent.seed, b);
        for (final tile in [c.primary, c.blue, c.yellow, c.pink, c.ink]) {
          expect(contrastRatio(backgroundForWhite(tile), white), greaterThanOrEqualTo(3), reason: '$tile');
        }
      });
    }
  }

  testWidgets('menu profil: ikon putih dengan aksen merah di mode gelap', (t) async {
    final c = CatatinColors.from(AppAccent.red.seed, Brightness.dark);
    await t.pumpWidget(
      MaterialApp(
        theme: themeFor(AppAccent.red.seed, Brightness.dark),
        home: IconTile(icon: Icons.palette_rounded, color: backgroundForWhite(c.primary), iconColor: c.onPrimary),
      ),
    );
    expect(t.widget<Icon>(find.byIcon(Icons.palette_rounded)).color, white);
  });

  testWidgets('kotak mulai belajar mengikuti aksen tema', (t) async {
    for (final accent in [AppAccent.violet, AppAccent.red, AppAccent.teal]) {
      final c = CatatinColors.from(accent.seed, Brightness.light);
      await t.pumpWidget(
        MaterialApp(
          theme: themeFor(accent.seed, Brightness.light),
          themeAnimationDuration: Duration.zero,
          home: Scaffold(body: StudyHero(count: 3, onTap: () {})),
        ),
      );
      final box = t.widget<DecoratedBox>(
        find.descendant(of: find.byType(StudyHero), matching: find.byType(DecoratedBox)).first,
      );
      expect((box.decoration as BoxDecoration).gradient, c.primaryGradient, reason: accent.name);
    }
  });
}
