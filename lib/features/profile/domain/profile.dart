class Profile {
  const Profile({required this.id, required this.fullName, required this.email, this.avatarPath});

  final String id;
  final String fullName;
  final String email;

  /// Path file foto lokal, null jika belum ada.
  final String? avatarPath;

  /// Huruf pertama dari maksimal 2 kata pertama; '?' jika nama kosong.
  String get initials {
    final words = fullName.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(2);
    final s = words.map((w) => w[0].toUpperCase()).join();
    return s.isEmpty ? '?' : s;
  }
}
