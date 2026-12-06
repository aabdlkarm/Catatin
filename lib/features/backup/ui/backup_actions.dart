import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/format.dart';
import '../../courses/ui/courses_controller.dart';
import '../../flashcards/ui/flashcards_controller.dart';
import '../../notes/ui/notes_controller.dart';
import '../../profile/ui/profile_controller.dart';
import '../../progress/ui/study_sessions_controller.dart';
import '../../settings/ui/settings_controller.dart';
import '../../tasks/ui/tasks_controller.dart';
import '../data/backup_file_gateway.dart';
import '../data/backup_service.dart';
import '../domain/backup.dart';

/// Alur ekspor/impor: kumpulkan data → file, dan file → validasi → pulihkan.
class BackupActions {
  BackupActions(this._ref);

  final Ref _ref;

  /// Nama file default, mis. `catatin-backup-20261206-1530.json`.
  static String fileName(DateTime now) => 'catatin-backup-${DateFormat('yyyyMMdd-HHmm').format(now)}.json';

  /// true bila file tersimpan, false bila dialog dibatalkan.
  Future<bool> export() async {
    final data = await _ref.read(backupServiceProvider).collect();
    return _ref.read(backupFileGatewayProvider).save(fileName(_ref.read(clockProvider)()), data.encode());
  }

  /// Pilih dan validasi file. null bila dibatalkan; [BackupException] bila tidak valid.
  Future<BackupData?> pick() async {
    final bytes = await _ref.read(backupFileGatewayProvider).pick();
    return bytes == null ? null : BackupData.decode(bytes);
  }

  /// Timpa data perangkat dengan [data], lalu muat ulang semua layar.
  Future<void> apply(BackupData data) async {
    await _ref.read(backupServiceProvider).restore(data);
    if (data.settings != null) await _ref.read(settingsControllerProvider.notifier).replace(data.settings!);
    _ref
      ..invalidate(tasksControllerProvider)
      ..invalidate(coursesControllerProvider)
      ..invalidate(flashcardsControllerProvider)
      ..invalidate(notesControllerProvider)
      ..invalidate(studySessionsControllerProvider)
      ..invalidate(profileControllerProvider);
  }
}

final backupActionsProvider = Provider<BackupActions>(BackupActions.new);
