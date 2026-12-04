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
    throw AuthException(_friendly(e));
  }
}

String _friendly(FirebaseAuthException e) {
  switch (e.code) {
    case 'email-already-in-use':
      return 'This email already has an account. Log in instead.';
    case 'weak-password':
      return 'Password must be at least 6 characters.';
    case 'invalid-email':
      return 'Please enter a valid email.';
    case 'operation-not-allowed':
      return 'Email/Password sign-in is not enabled in Firebase Console.';
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Wrong email or password.';
    case 'network-request-failed':
      return 'No network connection.';
    default:
      return '${e.code}: ${e.message}';
  }
}
}