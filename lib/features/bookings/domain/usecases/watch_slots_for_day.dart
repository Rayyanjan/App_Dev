import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../../venues/domain/entities/venue_unit.dart';
import '../entities/time_slot.dart';
import '../repositories/booking_repository.dart';
import '../slot_builder.dart';
import '../slot_time.dart';

/// Live slot grid: generates the day's slots, then overlays the bookings
/// that Firestore streams in.
class WatchSlotsForDay
    implements StreamUseCase<List<TimeSlot>, WatchSlotsParams> {
  final BookingRepository repository;
  final DateTime Function() _now;

  WatchSlotsForDay(this.repository, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  @override
  Stream<Either<Failure, List<TimeSlot>>> call(WatchSlotsParams p) {
    return repository
        .watchBookingsForDay(
          venueId: p.venue.id,
          unitId: p.unit.id,
          date: SlotTime.dateKey(p.date),
        )
        .map(
          (result) => result.map(
            (bookings) => SlotBuilder.build(
              openHour: p.venue.openHour,
              closeHour: p.venue.closeHour,
              slotMinutes: p.unit.slotMinutes,
              date: p.date,
              bookings: bookings,
              currentUserId: p.userId,
              now: _now(),
            ),
          ),
        );
  }
}

class WatchSlotsParams extends Equatable {
  final Venue venue;
  final VenueUnit unit;
  final DateTime date;
  final String userId;

  const WatchSlotsParams({
    required this.venue,
    required this.unit,
    required this.date,
    required this.userId,
  });

  @override
  List<Object?> get props => [venue, unit, date, userId];
}