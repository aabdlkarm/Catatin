import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_repository.dart';
import '../domain/profile.dart';
import '../domain/profile_repository.dart';

class ProfileController extends AsyncNotifier<Profile> {
  @override
  Future<Profile> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(profileRepositoryProvider).fetch();
  }

  Future<void> rename(String name) async {
    await ref.read(profileRepositoryProvider).updateName(name.trim());
    ref.invalidateSelf();
  }

  /// true jika foto diganti, false jika pemilih dibatalkan.
  Future<bool> changePhoto() async {
    final bytes = await ref.read(imagePickerProvider)();
    if (bytes == null) return false;
    await ref.read(profileRepositoryProvider).uploadAvatar(bytes);
    ref.invalidateSelf();
    return true;
  }

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();
}

final profileControllerProvider = AsyncNotifierProvider<ProfileController, Profile>(ProfileController.new);
