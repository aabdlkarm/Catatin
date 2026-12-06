import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/strings.dart';
import 'core/router/app_router.dart';
import 'core/ui/theme/app_theme.dart';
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
      (_, plan) => syncReminders(
        ref.read(notificationSchedulerProvider),
        plan,
        S.of(ref.read(settingsControllerProvider).language),
      ),
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(settingsControllerProvider.select((s) => s.language));
    return MaterialApp.router(
      title: 'Catatin',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: language.locale,
      supportedLocales: [for (final l in AppLanguage.values) l.locale],
      localizationsDelegates: const [SDelegate(), ...GlobalMaterialLocalizations.delegates],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
