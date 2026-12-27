import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class CancelBooking implements UseCase<Unit, CancelBookingParams> {
  final BookingRepository repository;
  final DateTime Function() _now;

  CancelBooking(this.repository, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  @override
  Future<Either<Failure, Unit>> call(CancelBookingParams params) async {
    final b = params.booking;

    if (b.userId != params.userId) {
      return const Left(
          PermissionFailure('You can only cancel your own bookings.'));
    }
    if (!b.isConfirmed) {
      return const Left(ValidationFailure('This booking is already cancelled.'));
    }
    if (!_startsAt(b).isAfter(_now())) {
      return const Left(
          ValidationFailure('Past bookings cannot be cancelled.'));
    }
    return repository.cancelBooking(bookingId: b.id, userId: params.userId);
  }

  DateTime _startsAt(Booking b) => DateTime(
        int.parse(b.date.substring(0, 4)),
        int.parse(b.date.substring(4, 6)),
        int.parse(b.date.substring(6, 8)),
        b.startMinutes ~/ 60,
        b.startMinutes % 60,
      );
}

class CancelBookingParams extends Equatable {
  final Booking booking;
  final String userId;

  const CancelBookingParams({required this.booking, required this.userId});

  @override
  List<Object?> get props => [booking, userId];
}