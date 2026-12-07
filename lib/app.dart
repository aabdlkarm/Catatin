import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/strings.dart';
import 'core/router/app_router.dart';
import 'core/ui/theme/app_theme.dart';
import 'core/ui/theme/catatin_colors.dart';
import 'core/ui/theme/theme_fade.dart';
import 'features/settings/domain/app_settings.dart';
import 'features/notifications/domain/notification_scheduler.dart';
import 'features/notifications/domain/reminder_plan.dart';
import 'features/notifications/ui/reminder_sync.dart';
import 'features/settings/ui/settings_controller.dart';

class CatatinApp extends ConsumerStatefulWidget {
  const CatatinApp({super.key});

  @override
  ConsumerState<CatatinApp> createState() => _CatatinAppState();
}

class _CatatinAppState extends ConsumerState<CatatinApp> {
  @override
  void initState() {
    super.initState();
    // Jadwalkan ulang pengingat setiap kali data/pengaturan berubah.
    ref.listenManual<List<Reminder>?>(
      reminderPlanProvider,
      (previous, plan) => syncReminders(
        ref.read(notificationSchedulerProvider),
        previous,
        plan,
        S.of(ref.read(settingsControllerProvider).language),
      ),
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(settingsControllerProvider.select((s) => s.language));
    final mode = ref.watch(settingsControllerProvider.select((s) => s.themeMode));
    final seed = ref.watch(settingsControllerProvider.select((s) => s.accent.seed));
    return MaterialApp.router(
      title: 'Catatin',
      debugShowCheckedModeBanner: false,
      theme: themeFor(seed, Brightness.light),
      darkTheme: themeFor(seed, Brightness.dark),
      // Interpolasi tema bawaan membangun ulang seluruh aplikasi di setiap
      // frame; transisinya diganti pudar ringan oleh [ThemeFade].
      themeAnimationDuration: Duration.zero,
      themeMode: switch (mode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      // Ikon status bar ikut terang/gelap meski layar tidak memakai AppBar.
      builder: (context, child) => AnnotatedRegion(
        value: overlayStyleFor(context.cc),
        child: ThemeFade(child: child ?? const SizedBox.shrink()),
      ),
      locale: language.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [SDelegate(), ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
