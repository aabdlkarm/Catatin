import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../../settings/data/local_settings_repository.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/backup.dart';

/// Membaca seluruh data LocalStore menjadi [BackupData] dan sebaliknya.
class BackupService {
  BackupService(this._store, {this.clock = DateTime.now});

  final LocalStore _store;
  final DateTime Function() clock;

  static const _profile = 'profile';

  Future<BackupData> collect() async {
    final collections = {for (final c in backupCollections) c: await _store.readList(c)};
    final profile = await _store.readMap(_profile) ?? const {};
    final settingsRow = await _store.readMap(LocalSettingsRepository.name);
    final avatarPath = profile['avatar_path'] as String?;
    final avatarFile = avatarPath == null ? null : File(avatarPath);
    final avatar = avatarFile != null && await avatarFile.exists() ? await avatarFile.readAsBytes() : null;
    return BackupData(
      collections: collections,
      profileName: profile['full_name'] as String?,
      avatar: avatar,
      settings: settingsRow == null ? null : AppSettings.fromJson(settingsRow),
      exportedAt: clock(),
    );
  }

  /// Ganti semua data dengan isi [data]. Pengaturan disimpan oleh pemanggil
  /// (lewat `SettingsController`) agar UI langsung ikut berubah.
  Future<void> restore(BackupData data) async {
    for (final c in backupCollections) {
      await _store.writeList(c, data.rows(c));
    }
    final profile = {...?await _store.readMap(_profile)};
    final oldAvatar = profile['avatar_path'] as String?;
    if (data.profileName != null) profile['full_name'] = data.profileName;
    profile.remove('avatar_path');
    if (data.avatar != null) {
      await _store.filesDir.create(recursive: true);
      final file = File('${_store.filesDir.path}/avatar_${clock().microsecondsSinceEpoch}.jpg');
      await file.writeAsBytes(data.avatar!, flush: true);
      profile['avatar_path'] = file.path;
    }
    await _store.writeMap(_profile, profile);
    if (oldAvatar != null && oldAvatar != profile['avatar_path']) {
      try {
        await File(oldAvatar).delete();
      } on FileSystemException {
        // Sudah tidak ada.
      }
    }
  }
}

final backupServiceProvider = Provider<BackupService>((ref) => BackupService(ref.watch(localStoreProvider)));
