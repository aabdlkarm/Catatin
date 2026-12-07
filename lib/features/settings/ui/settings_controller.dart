import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/strings.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(initialSettingsProvider);

  /// Terapkan langsung di UI, lalu simpan. Bila gagal simpan, kembalikan.
  Future<void> update(AppSettings Function(AppSettings) change) async {
    final before = state;
    final next = change(before);
    if (next == before) return;
    state = next;
    try {
      await ref.read(settingsRepositoryProvider).save(next);
    } catch (_) {
      state = before;
      rethrow;
    }
  }

  Future<void> setLanguage(AppLanguage l) => update((s) => s.copyWith(language: l));

  Future<void> setThemeMode(AppThemeMode m) => update((s) => s.copyWith(themeMode: m));

  Future<void> setAccent(AppAccent a) => update((s) => s.copyWith(accent: a));

  /// Dipakai impor cadangan: ganti seluruh pengaturan.
  Future<void> replace(AppSettings next) => update((_) => next);
}

final settingsControllerProvider = NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
