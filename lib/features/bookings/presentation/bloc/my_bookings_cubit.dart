import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/usecases/cancel_booking.dart';
import '../../domain/usecases/watch_my_bookings.dart';
import 'my_bookings_state.dart';

class MyBookingsCubit extends Cubit<MyBookingsState> {
  final WatchMyBookings watchMyBookings;
  final CancelBooking cancelBooking;
  final DateTime Function() _now;
  StreamSubscription? _sub;

  MyBookingsCubit({
    required this.watchMyBookings,
    required this.cancelBooking,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        super(const MyBookingsLoading());

  void watch(String userId) {
    emit(const MyBookingsLoading());
    _sub?.cancel();

    final Stream<Either<Failure, List<Booking>>> stream;
    try {
      stream = watchMyBookings(UserIdParams(userId));
    } catch (_) {
      emit(const MyBookingsError('Could not load your bookings.'));
      return;
    }

    _sub = stream.listen(
      (result) => result.fold(
        (failure) => emit(MyBookingsError(failure.message)),
        _onBookings,
      ),
      onError: (_) =>
          emit(const MyBookingsError('Could not load your bookings.')),
    );
  }

  void _onBookings(List<Booking> all) {
    if (all.isEmpty) {
      emit(const MyBookingsEmpty());
      return;
    }
    final now = _now();
    bool isUpcoming(Booking b) => b.isConfirmed && b.startsAt.isAfter(now);

    final upcoming = all.where(isUpcoming).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final past = all.where((b) => !isUpcoming(b)).toList();
    emit(MyBookingsLoaded(upcoming: upcoming, past: past));
  }

  /// Returns an error message, or null when the cancellation succeeded.
  Future<String?> cancel(Booking booking, String userId) async {
    final result = await cancelBooking(
      CancelBookingParams(booking: booking, userId: userId),
    );
    return result.fold((failure) => failure.message, (_) => null);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}