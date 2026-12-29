abstract class AuthRepository {
  Stream<String?> get uidChanges;
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> signOut();
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}