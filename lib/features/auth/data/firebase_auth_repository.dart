import 'package:firebase_auth/firebase_auth.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this.auth);
  final FirebaseAuth auth;

  @override
  Stream<String?> get uidChanges => auth.authStateChanges().map((u) => u?.uid);

  @override
  Future<void> signIn(String email, String password) => _run(() =>
      auth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signUp(String email, String password) => _run(() =>
      auth.createUserWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signOut() => auth.signOut();

  Future<void> _run(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthException(e.message ?? 'Authentication failed.');
    }
  }
}