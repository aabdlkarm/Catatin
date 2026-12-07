import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/theme/theme_fade.dart';
import '../domain/app_settings.dart';
import 'settings_controller.dart';

/// Lembar "Tampilan": mode terang/gelap/sistem + warna aksen.
/// Perubahan langsung diterapkan (dan disimpan) tanpa perlu menutup lembar.
Future<void> showAppearanceSheet(BuildContext context, {required VoidCallback onSaveFailed}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.cc.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => AppearanceSheet(onSaveFailed: onSaveFailed),
    );

class AppearanceSheet extends ConsumerWidget {
  const AppearanceSheet({super.key, required this.onSaveFailed});

  final VoidCallback onSaveFailed;

  /// Ganti tema dengan transisi pudar ringan ([ThemeFade]).
  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    try {
      await ThemeFade.run(context, action);
    } catch (_) {
      onSaveFailed();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final themeMode = ref.watch(settingsControllerProvider.select((s) => s.themeMode));
    final accent = ref.watch(settingsControllerProvider.select((s) => s.accent));
    final notifier = ref.read(settingsControllerProvider.notifier);
    final modes = [
      (AppThemeMode.system, s.themeSystem, Icons.brightness_auto_rounded),
      (AppThemeMode.light, s.themeLight, Icons.light_mode_rounded),
      (AppThemeMode.dark, s.themeDark, Icons.dark_mode_rounded),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.appearance, style: text.titleLarge),
            const SizedBox(height: 20),
            Text(s.themeModeLabel, style: text.labelLarge!.copyWith(color: cc.textSecondary)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: cc.primarySoft, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  for (final (mode, label, icon) in modes)
                    Expanded(
                      child: _ModeTab(
                        key: ValueKey('theme-${mode.name}'),
                        label: label,
                        icon: icon,
                        selected: themeMode == mode,
                        onTap: themeMode == mode ? () {} : () => _run(context, () => notifier.setThemeMode(mode)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(s.accentColor, style: text.labelLarge!.copyWith(color: cc.textSecondary)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final a in AppAccent.values)
                  _AccentSwatch(
                    key: ValueKey('accent-${a.name}'),
                    // Pratinjau sesuai mode yang sedang tampil.
                    colors: CatatinColors.from(a.seed, cc.brightness),
                    label: s.accentName(a.name),
                    selected: accent == a,
                    onTap: accent == a ? () {} : () => _run(context, () => notifier.setAccent(a)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({super.key, required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    final fg = selected ? cc.onPrimary : cc.primaryStrong;
    final radius = BorderRadius.circular(12);
    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(gradient: selected ? cc.primaryGradient : null, borderRadius: radius),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 6),
                    Text(label, style: Theme.of(context).textTheme.labelLarge!.copyWith(color: fg)),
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

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    super.key,
    required this.colors,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final CatatinColors colors;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cc = context.cc;
    return Tooltip(
      message: label,
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 48,
            height: 48,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? colors.primary : cc.border, width: 2),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: colors.primaryGradient),
              child: selected ? Icon(Icons.check_rounded, size: 20, color: colors.onPrimary) : null,
            ),
          ),
        ),
      ),
    );
  }
}
