import 'dart:async';

import '../../../core/data/local_store.dart';
import 'app_user.dart';
import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._store) {
    final email = _store.getString(_emailKey);
    _current = email == null ? null : AppUser(uid: 'local-user', email: email);
  }
  static const _emailKey = 'sparkle.auth.email';
  final LocalStore _store;
  final _controller = StreamController<AppUser?>.broadcast();
  AppUser? _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final stored = _store.getString(_emailKey);
    if (stored != null && stored.toLowerCase() != email.toLowerCase()) {
      throw const LocalAuthException('The email or password is incorrect.');
    }
    await _setUser(email);
  }

  @override
  Future<void> signUp({required String email, required String password}) =>
      _setUser(email);

  Future<void> _setUser(String email) async {
    await _store.setString(_emailKey, email);
    _current = AppUser(uid: 'local-user', email: email);
    _controller.add(_current);
  }

  @override
  Future<void> signOut() async {
    await _store.remove(_emailKey);
    _current = null;
    _controller.add(null);
  }
}
