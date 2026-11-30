import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/storage/local_store.dart';
import '../data/local_profile_repository.dart';
import 'profile.dart';

abstract class ProfileRepository {
  Future<Profile> fetch();
  Future<void> updateName(String name);

  /// Simpan foto profil di perangkat.
  Future<void> uploadAvatar(Uint8List bytes);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => LocalProfileRepository(ref.watch(localStoreProvider)),
);

/// Memilih foto dari galeri, diperkecil maks 512 px. null jika dibatalkan.
final imagePickerProvider = Provider<Future<Uint8List?> Function()>(
  (_) => () async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    return file?.readAsBytes();
  },
);
