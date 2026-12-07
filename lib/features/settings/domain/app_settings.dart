import '../../../core/l10n/strings.dart';

/// Pilihan waktu pengingat (menit sebelum acara).
const taskLeadOptions = [0, 15, 30, 60, 180, 1440];
const classLeadOptions = [0, 5, 10, 15, 30, 60];

/// Mode tampilan. `system` mengikuti pengaturan gelap/terang perangkat.
enum AppThemeMode {
  system,
  light,
  dark;

  static AppThemeMode fromName(Object? v) => values.firstWhere((m) => m.name == v, orElse: () => system);
}

/// Warna aksen pilihan pengguna (ARGB). Pertama = bawaan (token Figma).
enum AppAccent {
  violet(0xFF6C52E7),
  blue(0xFF2563EB),
  teal(0xFF0F766E),
  green(0xFF15803D),
  orange(0xFFD9480F),
  pink(0xFFDB2777),
  red(0xFFC53030),
  slate(0xFF475569);

  const AppAccent(this.seed);
  final int seed;

  static AppAccent fromName(Object? v) => values.firstWhere((a) => a.name == v, orElse: () => violet);
}

class AppSettings {
  const AppSettings({
    this.language = AppLanguage.id,
    this.notificationsEnabled = true,
    this.taskRemindersEnabled = true,
    this.taskLeadMinutes = 60,
    this.classRemindersEnabled = true,
    this.classLeadMinutes = 15,
    this.themeMode = AppThemeMode.system,
    this.accent = AppAccent.violet,
  });

  final AppLanguage language;

  /// Saklar utama: false = tidak ada pengingat sama sekali.
  final bool notificationsEnabled;
  final bool taskRemindersEnabled;
  final int taskLeadMinutes;
  final bool classRemindersEnabled;
  final int classLeadMinutes;
  final AppThemeMode themeMode;
  final AppAccent accent;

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
      themeMode: AppThemeMode.fromName(j['theme_mode']),
      accent: AppAccent.fromName(j['accent']),
    );
  }

  Map<String, dynamic> toJson() => {
    'language': language.code,
    'notifications_enabled': notificationsEnabled,
    'task_reminders_enabled': taskRemindersEnabled,
    'task_lead_minutes': taskLeadMinutes,
    'class_reminders_enabled': classRemindersEnabled,
    'class_lead_minutes': classLeadMinutes,
    'theme_mode': themeMode.name,
    'accent': accent.name,
  };

  AppSettings copyWith({
    AppLanguage? language,
    bool? notificationsEnabled,
    bool? taskRemindersEnabled,
    int? taskLeadMinutes,
    bool? classRemindersEnabled,
    int? classLeadMinutes,
    AppThemeMode? themeMode,
    AppAccent? accent,
  }) => AppSettings(
    language: language ?? this.language,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    taskRemindersEnabled: taskRemindersEnabled ?? this.taskRemindersEnabled,
    taskLeadMinutes: taskLeadMinutes ?? this.taskLeadMinutes,
    classRemindersEnabled: classRemindersEnabled ?? this.classRemindersEnabled,
    classLeadMinutes: classLeadMinutes ?? this.classLeadMinutes,
    themeMode: themeMode ?? this.themeMode,
    accent: accent ?? this.accent,
  );

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.notificationsEnabled == notificationsEnabled &&
      other.taskRemindersEnabled == taskRemindersEnabled &&
      other.taskLeadMinutes == taskLeadMinutes &&
      other.classRemindersEnabled == classRemindersEnabled &&
      other.classLeadMinutes == classLeadMinutes &&
      other.themeMode == themeMode &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(
    language,
    notificationsEnabled,
    taskRemindersEnabled,
    taskLeadMinutes,
    classRemindersEnabled,
    classLeadMinutes,
    themeMode,
    accent,
  );
}
