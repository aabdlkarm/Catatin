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
}
