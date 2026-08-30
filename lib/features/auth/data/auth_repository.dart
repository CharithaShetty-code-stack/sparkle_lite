import 'package:firebase_auth/firebase_auth.dart';

import 'app_user.dart';

abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<void> signUp({required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}

class LocalAuthException implements Exception {
  const LocalAuthException(this.message);
  final String message;
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) =>
        user == null ? null : AppUser(uid: user.uid, email: user.email ?? ''),
  );

  @override
  Future<void> signUp({required String email, required String password}) {
    return _auth
        .createUserWithEmailAndPassword(email: email, password: password)
        .then((_) {});
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    return _auth
        .signInWithEmailAndPassword(email: email, password: password)
        .then((_) {});
  }

  @override
  Future<void> signOut() => _auth.signOut();
}

String friendlyAuthError(Object error) {
  if (error is LocalAuthException) return error.message;
  if (error is! FirebaseAuthException) {
    return 'Something went wrong. Please try again.';
  }

  return switch (error.code) {
    'email-already-in-use' => 'An account already exists for this email.',
    'invalid-email' => 'Please enter a valid email address.',
    'invalid-credential' ||
    'user-not-found' ||
    'wrong-password' => 'The email or password is incorrect.',
    'weak-password' => 'Choose a stronger password with at least 6 characters.',
    'configuration-not-found' || 'operation-not-allowed' =>
      'Email and password sign-in is not enabled for this app yet.',
    'too-many-requests' => 'Too many attempts. Please wait and try again.',
    'network-request-failed' => 'Check your internet connection and try again.',
    _ => 'We could not complete that request. Please try again.',
  };
}
