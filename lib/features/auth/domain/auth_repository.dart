import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppUser {
  const AppUser({required this.id, required this.email});

  final String id;
  final String email;

  @override
  bool operator ==(Object other) => other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

abstract class AuthRepository {
  /// Memancarkan pengguna saat ini terlebih dahulu, lalu setiap perubahan.
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;

  /// Masuk. Versi lokal: tombol "Mulai" langsung membuat sesi di perangkat.
  Future<void> signIn();
  Future<void> signOut();
}

/// Di-override di `main` dengan `LocalAuthRepository` yang sudah dibuka
/// (status masuk harus terbaca sebelum router memutuskan halaman awal).
final authRepositoryProvider = Provider<AuthRepository>(
  (_) => throw UnimplementedError('authRepositoryProvider harus di-override'),
);

final authStateProvider = StreamProvider<AppUser?>((ref) => ref.watch(authRepositoryProvider).authStateChanges());

/// ID pengguna aktif. Controller data memantau ini agar ganti akun
/// selalu memuat ulang data (tidak pernah menampilkan cache akun lain).
final currentUserIdProvider = Provider<String?>((ref) => ref.watch(authStateProvider.select((s) => s.value?.id)));
