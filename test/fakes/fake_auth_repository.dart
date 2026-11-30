import 'dart:async';

import 'package:catatin_app/features/auth/domain/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? initial}) : _current = initial;

  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _current;
  Exception? nextError;
  Completer<void>? gate;
  int signInCalls = 0;
  int signOutCalls = 0;
  bool failSignOut = false;
  AppUser signInAs = const AppUser(id: 'u1', email: 'budi@gmail.com');

  void emit(AppUser? user) {
    _current = user;
    _controller.add(user);
  }

  @override
  AppUser? get currentUser => _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn() async {
    signInCalls++;
    if (gate != null) await gate!.future;
    final e = nextError;
    if (e != null) {
      nextError = null;
      throw e;
    }
    emit(signInAs);
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (failSignOut) throw Exception('sign out gagal');
    emit(null);
  }
}
