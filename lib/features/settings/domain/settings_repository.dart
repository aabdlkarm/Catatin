import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_settings_repository.dart';
import 'app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings s);
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => LocalSettingsRepository(ref.watch(localStoreProvider)),
);

/// Pengaturan yang dibaca di `main` sebelum aplikasi tampil (bahasa harus
/// sudah diketahui di frame pertama). Default dipakai di test.
final initialSettingsProvider = Provider<AppSettings>((_) => const AppSettings());
