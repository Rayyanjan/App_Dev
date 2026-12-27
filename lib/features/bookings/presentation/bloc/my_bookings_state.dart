import 'package:equatable/equatable.dart';
import '../../domain/entities/booking.dart';

sealed class MyBookingsState extends Equatable {
  const MyBookingsState();

  @override
  List<Object?> get props => [];
}

class MyBookingsLoading extends MyBookingsState {
  const MyBookingsLoading();
}

class MyBookingsEmpty extends MyBookingsState {
  const MyBookingsEmpty();
}

class MyBookingsLoaded extends MyBookingsState {
  final List<Booking> upcoming;
  final List<Booking> past;

  const MyBookingsLoaded({required this.upcoming, required this.past});

  @override
  List<Object?> get props => [upcoming, past];
}

class MyBookingsError extends MyBookingsState {
  final String message;
  const MyBookingsError(this.message);

  @override
  List<Object?> get props => [message];
}