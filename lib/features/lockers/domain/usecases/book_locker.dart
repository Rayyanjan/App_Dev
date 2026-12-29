import '../repositories/locker_repository.dart';

class BookLocker {
  const BookLocker(this.repository);
  final LockerRepository repository;

  Future<void> call(String lockerId, String uid) async {
    final locker = await repository.getLocker(lockerId);
    if (!locker.isAvailable) {
      throw const LockerException('This locker is booked already.');
    }
    if (await repository.heldLockerId(uid) != null) {
      throw const LockerException('You have a locker already.');
    }
    await repository.book(lockerId, uid);
  }
}