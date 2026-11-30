import 'dart:typed_data';

import 'package:catatin_app/features/profile/domain/profile.dart';
import 'package:catatin_app/features/profile/domain/profile_repository.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository([Profile? initial])
    : profile = initial ?? const Profile(id: 'u1', fullName: 'Budi Santoso', email: 'budi@gmail.com');

  Profile profile;
  String? updatedName;
  final uploaded = <Uint8List>[];
  bool failFetch = false;
  bool failWrite = false;

  @override
  Future<Profile> fetch() async {
    if (failFetch) throw Exception('fetch gagal');
    return profile;
  }

  @override
  Future<void> updateName(String name) async {
    if (failWrite) throw Exception('write gagal');
    updatedName = name;
    profile = Profile(id: profile.id, fullName: name, email: profile.email, avatarPath: profile.avatarPath);
  }

  @override
  Future<void> uploadAvatar(Uint8List bytes) async {
    if (failWrite) throw Exception('write gagal');
    uploaded.add(bytes);
  }
}
