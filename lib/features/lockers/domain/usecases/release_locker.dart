import '../repositories/locker_repository.dart';

class ReleaseLocker {
  const ReleaseLocker(this.repository);
  final LockerRepository repository;

  Future<void> call(String lockerId, String uid) async {
    final locker = await repository.getLocker(lockerId);
    if (locker.bookedBy != uid) {
      throw const LockerException('You can only release your locker.');
    }
    await repository.release(lockerId, uid);
  }
}

