import '../../../core/storage/local_store.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  LocalSettingsRepository(this._store);

  final LocalStore _store;

  static const name = 'settings';

  @override
  Future<AppSettings> load() async {
    try {
      final row = await _store.readMap(name);
      return row == null ? const AppSettings() : AppSettings.fromJson(row);
    } on Object {
      // File rusak tidak boleh membuat aplikasi gagal dibuka.
      return const AppSettings();
    }
  }

  @override
  Future<void> save(AppSettings s) => _store.writeMap(name, s.toJson());
}
