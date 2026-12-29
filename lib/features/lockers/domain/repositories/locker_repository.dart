import '../entities/locker.dart';

abstract class LockerRepository {
  Stream<List<Locker>> watchLockers();
  Future<Locker> getLocker(String lockerId);
  Future<String?> heldLockerId(String uid);
  Future<void> book(String lockerId, String uid);
  Future<void> release(String lockerId, String uid);
}

class LockerException implements Exception {
  const LockerException(this.message);
  final String message;
}