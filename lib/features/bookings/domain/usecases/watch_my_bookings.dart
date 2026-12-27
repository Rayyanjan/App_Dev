import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

class WatchMyBookings implements StreamUseCase<List<Booking>, UserIdParams> {
  final BookingRepository repository;
  const WatchMyBookings(this.repository);

  @override
  Stream<Either<Failure, List<Booking>>> call(UserIdParams params) =>
      repository.watchMyBookings(params.userId);
}

class UserIdParams extends Equatable {
  final String userId;
  const UserIdParams(this.userId);

  @override
  List<Object?> get props => [userId];
}