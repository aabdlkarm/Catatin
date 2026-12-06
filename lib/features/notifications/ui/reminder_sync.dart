import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../auth/domain/auth_repository.dart';
import '../../courses/ui/courses_controller.dart';
import '../../settings/ui/settings_controller.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/notification_scheduler.dart';
import '../domain/reminder_plan.dart';

/// Rencana pengingat saat ini; null selama data belum termuat.
final reminderPlanProvider = Provider<List<Reminder>?>((ref) {
  if (ref.watch(currentUserIdProvider) == null) return const [];
  final settings = ref.watch(settingsControllerProvider);
  final tasks = ref.watch(tasksControllerProvider).value;
  final courses = ref.watch(coursesControllerProvider).value;
  if (tasks == null || courses == null) return null;
  return planReminders(
    tasks: tasks,
    courses: courses,
    settings: settings,
    now: ref.watch(clockProvider)(),
    strings: S.of(settings.language),
  );
});

/// Ganti jadwal di perangkat setiap kali rencana berubah (tugas, matkul,
/// bahasa, atau pengaturan notifikasi). Dipasang sekali di akar aplikasi.
void syncReminders(NotificationScheduler scheduler, List<Reminder>? plan, S strings) {
  if (plan == null) return;
  unawaited(scheduler.replaceAll(plan, strings).catchError((Object _) {}));
}
