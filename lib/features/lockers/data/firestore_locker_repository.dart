import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/entities/locker.dart';
import '../domain/repositories/locker_repository.dart';

class FirestoreLockerRepository implements LockerRepository {
  FirestoreLockerRepository(this.db);
  final FirebaseFirestore db;

  DocumentReference<Map<String, dynamic>> _locker(String id) =>
      db.collection('lockers').doc(id);
  DocumentReference<Map<String, dynamic>> _booking(String uid) =>
      db.collection('bookings').doc(uid);

  Locker _toLocker(DocumentSnapshot<Map<String, dynamic>> doc) => Locker(
        id: doc.id,
        number: doc.data()!['lockerNumber'] as int,
        bookedBy: doc.data()!['bookedBy'] as String?,
      );

  @override
  Stream<List<Locker>> watchLockers() => db
      .collection('lockers')
      .orderBy('lockerNumber')
      .snapshots()
      .map((s) => s.docs.map(_toLocker).toList());

  @override
  Future<Locker> getLocker(String lockerId) async =>
      _toLocker(await _locker(lockerId).get());

  @override
  Future<String?> heldLockerId(String uid) async =>
      (await _booking(uid).get()).data()?['lockerId'] as String?;

  @override
  Future<void> book(String lockerId, String uid) =>
      db.runTransaction((tx) async {
        final locker = await tx.get(_locker(lockerId));
        final booking = await tx.get(_booking(uid));
        if (locker.data()!['bookedBy'] != null) {
          throw const LockerException('This locker is booked already.');
        }
        if (booking.exists) {
          throw const LockerException('You have a locker already.');
        }
        tx.update(_locker(lockerId), {'status': 'booked', 'bookedBy': uid});
        tx.set(_booking(uid), {'lockerId': lockerId});
      });

  @override
  Future<void> release(String lockerId, String uid) =>
      db.runTransaction((tx) async {
        final locker = await tx.get(_locker(lockerId));
        if (locker.data()!['bookedBy'] != uid) {
          throw const LockerException('You can only release your locker.');
        }
        tx.update(_locker(lockerId), {'status': 'available', 'bookedBy': null});
        tx.delete(_booking(uid));
      });
}