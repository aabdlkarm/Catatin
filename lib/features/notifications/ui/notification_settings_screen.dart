import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_card.dart';
import '../../../core/ui/filter_chips.dart';
import '../../../core/ui/theme/catatin_colors.dart';
import '../../../core/ui/top_bar.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/ui/settings_controller.dart';
import '../domain/notification_scheduler.dart';
import 'reminder_sync.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  Future<void> _update(BuildContext context, WidgetRef ref, AppSettings Function(AppSettings) change) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.s.saveFailed;
    try {
      await ref.read(settingsControllerProvider.notifier).update(change);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _toggleAll(BuildContext context, WidgetRef ref, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    final denied = context.s.permissionDenied;
    if (on && !await ref.read(notificationSchedulerProvider).requestPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
    }
    if (context.mounted) await _update(context, ref, (s) => s.copyWith(notificationsEnabled: on));
  }

  Future<void> _test(BuildContext context, WidgetRef ref) async {
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    final scheduler = ref.read(notificationSchedulerProvider);
    if (!await scheduler.requestPermission()) {
      messenger.showSnackBar(SnackBar(content: Text(s.permissionDenied)));
      return;
    }
    await scheduler.showTest(s);
    messenger.showSnackBar(SnackBar(content: Text(s.testNotificationSent)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = context.s;
    final cc = context.cc;
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsControllerProvider);
    final plan = ref.watch(reminderPlanProvider);
    final on = settings.notificationsEnabled;

    Widget leadChips(List<int> options, int selected, bool enabled, ValueChanged<int> onSelected) => IgnorePointer(
      ignoring: !enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(s.remindBefore, style: text.bodySmall),
            ),
            FilterChipBar(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              groups: [
                FilterChipGroup<int>(
                  selected: selected,
                  onSelected: onSelected,
                  options: [for (final m in options) FilterOption(m, s.leadTime(m))],
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return Scaffold(
      appBar: AppTopBar.back(s.notifications),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + MediaQuery.viewPaddingOf(context).bottom),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              key: const ValueKey('switch-notifications'),
              value: on,
              onChanged: (v) => _toggleAll(context, ref, v),
              title: Text(s.notificationsAll, style: text.labelLarge),
              subtitle: Text(s.notificationsAllHint, style: text.bodySmall),
              secondary: Icon(Icons.notifications_active_rounded, color: cc.primary),
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  key: const ValueKey('switch-task-reminders'),
                  value: settings.taskRemindersEnabled,
                  onChanged: on ? (v) => _update(context, ref, (x) => x.copyWith(taskRemindersEnabled: v)) : null,
                  title: Text(s.taskReminders, style: text.labelLarge),
                  subtitle: Text(s.taskRemindersHint, style: text.bodySmall),
                  secondary: Icon(Icons.checklist_rounded, color: cc.yellow),
                ),
                leadChips(
                  taskLeadOptions,
                  settings.taskLeadMinutes,
                  on && settings.taskRemindersEnabled,
                  (m) => _update(context, ref, (x) => x.copyWith(taskLeadMinutes: m)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  key: const ValueKey('switch-class-reminders'),
                  value: settings.classRemindersEnabled,
                  onChanged: on ? (v) => _update(context, ref, (x) => x.copyWith(classRemindersEnabled: v)) : null,
                  title: Text(s.classReminders, style: text.labelLarge),
                  subtitle: Text(s.classRemindersHint, style: text.bodySmall),
                  secondary: Icon(Icons.school_rounded, color: cc.blue),
                ),
                leadChips(
                  classLeadOptions,
                  settings.classLeadMinutes,
                  on && settings.classRemindersEnabled,
                  (m) => _update(context, ref, (x) => x.copyWith(classLeadMinutes: m)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (plan != null)
            Text(s.scheduledCount(plan.length), textAlign: TextAlign.center, style: text.bodySmall),
          const SizedBox(height: 16),
          AppButton(
            label: s.testNotification,
            variant: AppButtonVariant.secondary,
            icon: const Icon(Icons.notifications_rounded),
            onPressed: on ? () => _test(context, ref) : null,
          ),
        ],
      ),
    );
  }
}
