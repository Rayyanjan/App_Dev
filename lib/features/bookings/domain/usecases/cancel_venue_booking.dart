import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class CancelVenueBooking {
  final BookingRepository repository;
  const CancelVenueBooking(this.repository);

  Future<Either<Failure, Unit>> call({
    required Booking booking,
    required String venueOwnerId,
    required String userId,
  }) async {
    if (venueOwnerId != userId) {
      return const Left(
          PermissionFailure('You can only manage your own venues.'));
    }
    if (!booking.isConfirmed) {
      return const Left(ValidationFailure('This booking is already cancelled.'));
    }
    return repository.cancelAsOwner(booking.id);
  }
}