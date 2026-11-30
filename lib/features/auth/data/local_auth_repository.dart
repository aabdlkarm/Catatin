import 'dart:async';

import '../../../core/storage/local_store.dart';
import '../domain/auth_repository.dart';

/// Email tampilan saja: aplikasi berjalan lokal tanpa akun sungguhan.
const localEmail = 'pengguna@catatin.local';
const localUser = AppUser(id: 'local', email: localEmail);

/// Masuk lokal: tombol "Mulai" langsung masuk sebagai [localUser].
/// Status masuk disimpan agar tetap masuk setelah aplikasi dibuka ulang.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository._(this._store, this._current);

  static const _collection = 'session';

  static Future<LocalAuthRepository> open(LocalStore store) async {
    final session = await store.readMap(_collection);
    return LocalAuthRepository._(store, session?['signed_in'] == true ? localUser : null);
  }

  final LocalStore _store;
  final _changes = StreamController<AppUser?>.broadcast();
  AppUser? _current;

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _changes.stream;
  }

  Future<void> _set(AppUser? user) async {
    await _store.writeMap(_collection, {'signed_in': user != null});
    _current = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn() => _set(localUser);

  @override
  Future<void> signOut() => _set(null);
}
