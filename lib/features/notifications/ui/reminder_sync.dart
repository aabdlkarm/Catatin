import 'dart:async';

import 'package:flutter/foundation.dart';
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
  // Hanya bagian pengaturan yang memengaruhi pengingat. Mengganti tema atau
  // aksen tidak boleh menghitung ulang rencana dan menjadwalkan ulang semua
  // notifikasi (panggilan platform yang berat, tepat saat tema sedang berganti).
  ref.watch(
    settingsControllerProvider.select(
      (s) => (
        s.language,
        s.notificationsEnabled,
        s.taskRemindersEnabled,
        s.taskLeadMinutes,
        s.classRemindersEnabled,
        s.classLeadMinutes,
      ),
    ),
  );
  final settings = ref.read(settingsControllerProvider);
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
///
/// Rencana dihitung ulang setiap tugas/matkul berubah, termasuk perubahan yang
/// tidak menyentuh pengingat (mis. tugas tanpa deadline dicentang, absensi
/// matkul ditambah). Bila isinya sama dengan [previous], jangan sentuh perangkat.
void syncReminders(NotificationScheduler scheduler, List<Reminder>? previous, List<Reminder>? plan, S strings) {
  if (plan == null) return;
  if (previous != null && listEquals(previous, plan)) return;
  unawaited(scheduler.replaceAll(plan, strings).catchError((Object _) {}));
}
