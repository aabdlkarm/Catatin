import 'package:catatin_app/core/ui/theme/app_theme.dart';
import 'package:catatin_app/core/ui/theme/catatin_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('buildTheme memakai token Figma', () {
    final t = buildTheme();
    expect(t.colorScheme.primary, const Color(0xFF6C52E7));
    expect(t.scaffoldBackgroundColor, const Color(0xFFF7F5FF));
    expect(t.colorScheme.error, const Color(0xFFC93432));
    expect(t.textTheme.headlineSmall!.fontSize, 24);
    expect(t.textTheme.headlineSmall!.fontWeight, FontWeight.w700);
    expect(t.textTheme.labelSmall!.letterSpacing, 0.5);
    expect(t.textTheme.bodyMedium!.fontFamily, 'PlusJakartaSans');
    final c = t.extension<CatatinColors>()!;
    expect(c.primaryGradient.colors, const [Color(0xFF6A5AE8), Color(0xFF6C52E7), Color(0xFF694AE5)]);
    expect(c.cardShadow.color, const Color(0x1F6C52E7));
    expect(t.inputDecorationTheme.floatingLabelBehavior, FloatingLabelBehavior.always);
  });

  testWidgets('context.cc jatuh ke light tanpa extension', (t) async {
    late CatatinColors c;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (ctx) {
            c = ctx.cc;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(c, same(CatatinColors.light));
  });

  test('aksen ungu + terang = token Figma persis', () {
    expect(CatatinColors.from(0xFF6C52E7, Brightness.light), same(CatatinColors.light));
  });

  double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  for (final seed in [0xFF6C52E7, 0xFF2563EB, 0xFF0F766E, 0xFF15803D, 0xFFD9480F, 0xFFDB2777, 0xFFC53030, 0xFF475569]) {
    for (final b in Brightness.values) {
      test('palet ${seed.toRadixString(16)} $b: teks terbaca', () {
        final c = CatatinColors.from(seed, b);
        expect(c.brightness, b);
        expect(contrast(c.textPrimary, c.card), greaterThan(7));
        expect(contrast(c.textPrimary, c.page), greaterThan(7));
        expect(contrast(c.textSecondary, c.card), greaterThan(4.5));
        expect(contrast(c.primaryStrong, c.primarySoft), greaterThan(4.5));
        expect(contrast(c.onPrimary, c.primary), greaterThan(3));
        final t = buildTheme(c);
        expect(t.brightness, b);
        expect(t.scaffoldBackgroundColor, c.page);
      });
    }
  }

  test('lerp antar palet berjalan mulus', () {
    final a = CatatinColors.light, d = CatatinColors.from(0xFF6C52E7, Brightness.dark);
    expect(a.lerp(d, 0).page, a.page);
    expect(a.lerp(d, 1).page, d.page);
    expect(a.lerp(d, 1).isDark, isTrue);
  });
}
