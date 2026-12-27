import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/booking_model.dart';

abstract class BookingRemoteDataSource {
  Stream<List<BookingModel>> watchBookingsForDay({
    required String venueId,
    required String unitId,
    required String date,
  });
  Stream<List<BookingModel>> watchMyBookings(String userId);
  Future<List<BookingModel>> getMyBookingsOn(String userId, String date);
  Future<void> bookSlot(BookingModel booking);
  Future<void> cancelBooking({
    required String bookingId,
    required String userId,
  });
  Stream<List<BookingModel>> watchVenueBookings(String venueId);
  Future<void> cancelAsOwner(String bookingId);
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final FirebaseFirestore firestore;
  const BookingRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _bookings =>
      firestore.collection('bookings');

  // Three equality filters need no composite index: Firestore merges the
  // built-in single-field indexes. If the console ever asks for one, it
  // prints a link to click.
  @override
  Stream<List<BookingModel>> watchBookingsForDay({
    required String venueId,
    required String unitId,
    required String date,
  }) {
    return _bookings
        .where('venueId', isEqualTo: venueId)
        .where('unitId', isEqualTo: unitId)
        .where('date', isEqualTo: date)
        .snapshots()
        .map((snap) => snap.docs.map(BookingModel.fromFirestore).toList());
  }

  @override
  Stream<List<BookingModel>> watchMyBookings(String userId) {
    return _bookings
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(BookingModel.fromFirestore).toList();
      // Sorted here, newest first, so no composite index is needed.
      list.sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        return byDate != 0 ? byDate : b.startTime.compareTo(a.startTime);
      });
      return list;
    });
  }

  @override
  Future<List<BookingModel>> getMyBookingsOn(
    String userId,
    String date,
  ) async {
    try {
      final snap = await _bookings
          .where('userId', isEqualTo: userId)
          .where('date', isEqualTo: date)
          .get();
      return snap.docs.map(BookingModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  /// THE PROTECTED WRITE.
  /// The document ID is {venueId}_{unitId}_{yyyyMMdd}_{HHmm}, so every user
  /// who taps this slot contends for the SAME document. The transaction
  /// reads it first. If Firestore sees that the document changed before our
  /// commit, it re-runs this function, which then finds the slot confirmed
  /// and aborts. Exactly one commit can succeed.
  @override
  Future<void> bookSlot(BookingModel booking) async {
    final ref = _bookings.doc(booking.id);
    try {
      await firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (snap.exists && snap.data()?['status'] == 'confirmed') {
          throw const SlotTakenException();
        }
        // Either no document yet, or a cancelled one being re-booked.
        tx.set(ref, {
          ...booking.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> cancelBooking({
    required String bookingId,
    required String userId,
  }) async {
    final ref = _bookings.doc(bookingId);
    try {
      await firestore.runTransaction((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) throw const NotFoundException();
        final data = snap.data()!;
        if (data['userId'] != userId) throw const PermissionException();
        if (data['status'] != 'confirmed') return; // already cancelled
        tx.update(ref, {
          'status': 'cancelled',
          'cancelledAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  Exception _mapError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const PermissionException();
      case 'unavailable':
        return const NetworkException();
      default:
        return ServerException(e.message ?? 'Booking failed.');
    }
  }

    @override
  Stream<List<BookingModel>> watchVenueBookings(String venueId) => _bookings
      .where('venueId', isEqualTo: venueId)
      .snapshots()
      .map((snap) => snap.docs.map(BookingModel.fromFirestore).toList());

  // The security rules check that the caller owns the venue.
  @override
  Future<void> cancelAsOwner(String bookingId) async {
    try {
      await _bookings.doc(bookingId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }
}