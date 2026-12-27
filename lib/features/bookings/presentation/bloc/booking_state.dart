import 'package:equatable/equatable.dart';
import '../../domain/entities/booking.dart';

sealed class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingIdle extends BookingState {
  const BookingIdle();
}

class BookingInProgress extends BookingState {
  const BookingInProgress();
}

class BookingSuccess extends BookingState {
  final Booking booking;
  const BookingSuccess(this.booking);

  @override
  List<Object?> get props => [booking];
}

class BookingFailure extends BookingState {
  final String message;
  final bool slotTaken;
  const BookingFailure(this.message, {this.slotTaken = false});

  @override
  List<Object?> get props => [message, slotTaken];
}