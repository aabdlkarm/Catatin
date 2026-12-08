import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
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
import 'features/widget/data/home_widget_gateway.dart';
import 'features/widget/domain/widget_agenda.dart';
import 'features/widget/domain/widget_links.dart';
import 'features/widget/ui/widget_agenda_provider.dart';

class CatatinApp extends ConsumerStatefulWidget {
  const CatatinApp({super.key});

  @override
  ConsumerState<CatatinApp> createState() => _CatatinAppState();
}

class _CatatinAppState extends ConsumerState<CatatinApp> {
  StreamSubscription<Uri?>? _widgetClicks;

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
    // Perbarui widget agenda layar utama setiap kali tugas, jadwal, bahasa, atau aksen berubah.
    final widgetSync = WidgetSync(ref.read(homeWidgetGatewayProvider));
    ref.listenManual<WidgetAgenda?>(
      widgetAgendaProvider,
      (_, agenda) => widgetSync.sync(agenda),
      fireImmediately: true,
    );
    unawaited(_listenWidgetClicks());
  }

  /// Buka layar yang dituju bila aplikasi dibuka dari widget (mis. tombol "+" atau satu acara).
  Future<void> _listenWidgetClicks() async {
    if (!Platform.isAndroid) return;
    try {
      _openFromWidget(await HomeWidget.initiallyLaunchedFromHomeWidget());
      _widgetClicks = HomeWidget.widgetClicked.listen(_openFromWidget);
    } on Object catch (e) {
      debugPrint('Klik widget tidak dipantau: $e');
    }
  }

  void _openFromWidget(Uri? uri) {
    final route = widgetLinkToRoute(uri);
    if (route != null && mounted) ref.read(routerProvider).go(route);
  }

  @override
  void dispose() {
    _widgetClicks?.cancel();
    super.dispose();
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
