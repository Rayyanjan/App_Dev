import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/booking.dart';
import '../../domain/usecases/cancel_venue_booking.dart';
import '../../domain/usecases/watch_venue_bookings.dart';

class VenueBookingsState extends Equatable {
  final List<Booking>? bookings; // null while loading
  final String? error;
  const VenueBookingsState({this.bookings, this.error});

  @override
  List<Object?> get props => [bookings, error];
}

class VenueBookingsCubit extends Cubit<VenueBookingsState> {
  final WatchVenueBookings watchVenueBookings;
  final CancelVenueBooking cancelVenueBooking;
  StreamSubscription<dynamic>? _sub;

  VenueBookingsCubit({
    required this.watchVenueBookings,
    required this.cancelVenueBooking,
  }) : super(const VenueBookingsState());

  Future<void> load(String venueId) async {
    await _sub?.cancel();
    emit(const VenueBookingsState());
    _sub = watchVenueBookings(venueId).listen((result) => result.fold(
          (f) => emit(VenueBookingsState(error: f.message)),
          (all) {
            final now = DateTime.now();
            final upcoming = all
                .where((b) => b.isConfirmed && b.startsAt.isAfter(now))
                .toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
            emit(VenueBookingsState(bookings: upcoming));
          },
        ));
  }

  /// Returns an error message, or null on success.
  Future<String?> cancel(Booking booking, String ownerId) async {
    final result = await cancelVenueBooking(
      booking: booking,
      venueOwnerId: ownerId,
      userId: ownerId,
    );
    return result.fold((f) => f.message, (_) => null);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}