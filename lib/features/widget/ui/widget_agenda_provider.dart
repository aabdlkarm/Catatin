import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../core/l10n/strings.dart';
import '../../auth/domain/auth_repository.dart';
import '../../courses/ui/courses_controller.dart';
import '../../settings/ui/settings_controller.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../domain/widget_agenda.dart';

/// Agenda widget layar utama saat ini; null selama data belum termuat.
final widgetAgendaProvider = Provider<WidgetAgenda?>((ref) {
  // Hanya bahasa & aksen dari pengaturan yang memengaruhi widget.
  final (language, seed) = ref.watch(settingsControllerProvider.select((s) => (s.language, s.accent.seed)));
  final s = S.of(language);
  if (ref.watch(currentUserIdProvider) == null) return signedOutWidgetAgenda(s: s, accentSeed: seed);
  final tasks = ref.watch(tasksControllerProvider).value;
  final courses = ref.watch(coursesControllerProvider).value;
  if (tasks == null || courses == null) return null;
  return buildWidgetAgenda(tasks: tasks, courses: courses, now: ref.read(clockProvider)(), s: s, accentSeed: seed);
});
