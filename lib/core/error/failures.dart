import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong. Please try again.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'You do not have permission to do this.']);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Item not found.']);
}

// Booking-specific failures; you'll use these in M3
class SlotTakenFailure extends Failure {
  const SlotTakenFailure([super.message = 'This slot was just booked.']);
}

class OverlappingBookingFailure extends Failure {
  const OverlappingBookingFailure([super.message = 'You already have a booking at this time.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}