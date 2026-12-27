class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Server error']);
}

class SlotTakenException implements Exception {
  const SlotTakenException();
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

class NetworkException implements Exception {
  const NetworkException();
}

class NotFoundException implements Exception {
  const NotFoundException();
}

class PermissionException implements Exception {
  const PermissionException();
}