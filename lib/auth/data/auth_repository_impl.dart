import 'package:firebase_auth/firebase_auth.dart';
import '../domain/auth_domain.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _auth;
  AuthRepositoryImpl(this._auth);

  @override
  Stream<String?> authChanges() => _auth.authStateChanges().map((u) => u?.uid);

  @override
  Future<void> signIn(String email, String password) =>
      _wrap(() => _auth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signUp(String email, String password) =>
      _wrap(() => _auth.createUserWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signOut() => _auth.signOut();

  Future<void> _wrap(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Authentication failed');
    }
  }
}