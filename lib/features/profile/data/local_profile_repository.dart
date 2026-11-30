import 'dart:io';
import 'dart:typed_data';

import '../../../core/storage/local_store.dart';
import '../../auth/data/local_auth_repository.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._store, {this.clock = DateTime.now});

  final LocalStore _store;
  final DateTime Function() clock;

  static const _name = 'profile';
  static const defaultName = 'Pengguna Catatin';

  Future<Map<String, dynamic>> _row() async => await _store.readMap(_name) ?? {'full_name': defaultName};

  @override
  Future<Profile> fetch() async {
    final row = await _row();
    return Profile(
      id: localUser.id,
      fullName: row['full_name'] as String? ?? defaultName,
      email: localEmail,
      avatarPath: row['avatar_path'] as String?,
    );
  }

  @override
  Future<void> updateName(String name) async => _store.writeMap(_name, {...await _row(), 'full_name': name.trim()});

  /// Simpan foto sebagai file baru (nama unik agar cache gambar ikut berganti),
  /// lalu hapus file lama.
  @override
  Future<void> uploadAvatar(Uint8List bytes) async {
    final row = await _row();
    final dir = _store.filesDir;
    await dir.create(recursive: true);
    final file = File('${dir.path}/avatar_${clock().microsecondsSinceEpoch}.jpg');
    await file.writeAsBytes(bytes, flush: true);
    await _store.writeMap(_name, {...row, 'avatar_path': file.path});
    final old = row['avatar_path'] as String?;
    if (old != null && old != file.path) {
      try {
        await File(old).delete();
      } on FileSystemException {
        // File lama sudah tidak ada: abaikan.
      }
    }
  }
}
