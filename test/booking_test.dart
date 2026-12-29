import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:final_exam/features/lockers/domain/entities/locker.dart';
import 'package:final_exam/features/lockers/domain/repositories/locker_repository.dart';
import 'package:final_exam/features/lockers/domain/usecases/book_locker.dart';
import 'package:final_exam/features/lockers/domain/usecases/release_locker.dart';

class MockRepo extends Mock implements LockerRepository {}

void main() {
  late MockRepo repo;

  setUp(() {
    repo = MockRepo();
    when(() => repo.heldLockerId('me')).thenAnswer((_) async => null);
    when(() => repo.book(any(), any())).thenAnswer((_) async {});
    when(() => repo.release(any(), any())).thenAnswer((_) async {});
  });

  void lockerOwnedBy(String? uid) {
    when(() => repo.getLocker('1')).thenAnswer(
        (_) async => Locker(id: '1', number: 1, bookedBy: uid));
  }

  final rejected = throwsA(isA<LockerException>());

  test('books a free locker', () async {
    lockerOwnedBy(null);
    await BookLocker(repo)('1', 'me');
    verify(() => repo.book('1', 'me')).called(1);
  });

  test('rejects a taken locker', () async {
    lockerOwnedBy('other');
    await expectLater(BookLocker(repo)('1', 'me'), rejected);
    verifyNever(() => repo.book(any(), any()));
  });

  test('rejects a second locker', () async {
    lockerOwnedBy(null);
    when(() => repo.heldLockerId('me')).thenAnswer((_) async => '2');
    await expectLater(BookLocker(repo)('1', 'me'), rejected);
    verifyNever(() => repo.book(any(), any()));
  });

  test('releases your own locker', () async {
    lockerOwnedBy('me');
    await ReleaseLocker(repo)('1', 'me');
    verify(() => repo.release('1', 'me')).called(1);
  });

  test('cannot release someone else\'s locker', () async {
    lockerOwnedBy('other');
    await expectLater(ReleaseLocker(repo)('1', 'me'), rejected);
    verifyNever(() => repo.release(any(), any()));
  });
}