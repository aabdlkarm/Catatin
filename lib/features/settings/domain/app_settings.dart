import '../../../core/l10n/strings.dart';

/// Pilihan waktu pengingat (menit sebelum acara).
const taskLeadOptions = [0, 15, 30, 60, 180, 1440];
const classLeadOptions = [0, 5, 10, 15, 30, 60];

class AppSettings {
  const AppSettings({
    this.language = AppLanguage.id,
    this.notificationsEnabled = true,
    this.taskRemindersEnabled = true,
    this.taskLeadMinutes = 60,
    this.classRemindersEnabled = true,
    this.classLeadMinutes = 15,
  });

  final AppLanguage language;

  /// Saklar utama: false = tidak ada pengingat sama sekali.
  final bool notificationsEnabled;
  final bool taskRemindersEnabled;
  final int taskLeadMinutes;
  final bool classRemindersEnabled;
  final int classLeadMinutes;

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    // Nilai bertipe salah (file rusak / cadangan lama) kembali ke default.
    int lead(Object? v, List<int> options, int fallback) {
      final n = v is num ? v.toInt() : null;
      return n != null && options.contains(n) ? n : fallback;
    }

    bool flag(Object? v) => v is bool ? v : true;
    final lang = j['language'];

    return AppSettings(
      language: AppLanguage.fromCode(lang is String ? lang : null),
      notificationsEnabled: flag(j['notifications_enabled']),
      taskRemindersEnabled: flag(j['task_reminders_enabled']),
      taskLeadMinutes: lead(j['task_lead_minutes'], taskLeadOptions, 60),
      classRemindersEnabled: flag(j['class_reminders_enabled']),
      classLeadMinutes: lead(j['class_lead_minutes'], classLeadOptions, 15),
    );
  }

  Map<String, dynamic> toJson() => {
    'language': language.code,
    'notifications_enabled': notificationsEnabled,
    'task_reminders_enabled': taskRemindersEnabled,
    'task_lead_minutes': taskLeadMinutes,
    'class_reminders_enabled': classRemindersEnabled,
    'class_lead_minutes': classLeadMinutes,
  };

  AppSettings copyWith({
    AppLanguage? language,
    bool? notificationsEnabled,
    bool? taskRemindersEnabled,
    int? taskLeadMinutes,
    bool? classRemindersEnabled,
    int? classLeadMinutes,
  }) => AppSettings(
    language: language ?? this.language,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    taskRemindersEnabled: taskRemindersEnabled ?? this.taskRemindersEnabled,
    taskLeadMinutes: taskLeadMinutes ?? this.taskLeadMinutes,
    classRemindersEnabled: classRemindersEnabled ?? this.classRemindersEnabled,
    classLeadMinutes: classLeadMinutes ?? this.classLeadMinutes,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.notificationsEnabled == notificationsEnabled &&
      other.taskRemindersEnabled == taskRemindersEnabled &&
      other.taskLeadMinutes == taskLeadMinutes &&
      other.classRemindersEnabled == classRemindersEnabled &&
      other.classLeadMinutes == classLeadMinutes;

  @override
  int get hashCode => Object.hash(
    language,
    notificationsEnabled,
    taskRemindersEnabled,
    taskLeadMinutes,
    classRemindersEnabled,
    classLeadMinutes,
  );
}
