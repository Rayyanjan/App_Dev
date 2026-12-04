class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}

abstract class AuthRepository {
  
  Stream<String?> authChanges();
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> signOut();
}