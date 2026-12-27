import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/booking.dart';

abstract class BookingRepository {
  /// Live bookings for one unit on one day (drives the slot grid).
  Stream<Either<Failure, List<Booking>>> watchBookingsForDay({
    required String venueId,
    required String unitId,
    required String date,
  });

  /// Live list of the user's bookings (My Bookings screen).
  Stream<Either<Failure, List<Booking>>> watchMyBookings(String userId);

  /// One-off read used for the overlap pre-check.
  Future<Either<Failure, List<Booking>>> getMyBookingsOn(
    String userId,
    String date,
  );

  /// Runs the Firestore transaction. Fails with [SlotTakenFailure] if the
  /// slot is already confirmed.
  Future<Either<Failure, Booking>> bookSlot(Booking booking);

  /// Transaction that only cancels when the booking belongs to [userId].
  Future<Either<Failure, Unit>> cancelBooking({
    required String bookingId,
    required String userId,
  });

  Stream<Either<Failure, List<Booking>>> watchVenueBookings(String venueId);
  Future<Either<Failure, Unit>> cancelAsOwner(String bookingId);
}