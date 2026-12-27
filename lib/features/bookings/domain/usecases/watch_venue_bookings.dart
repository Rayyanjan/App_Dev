import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class WatchVenueBookings {
  final BookingRepository repository;
  const WatchVenueBookings(this.repository);

  Stream<Either<Failure, List<Booking>>> call(String venueId) =>
      repository.watchVenueBookings(venueId);
}