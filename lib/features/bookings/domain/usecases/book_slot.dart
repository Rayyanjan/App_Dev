import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../../venues/domain/entities/venue_unit.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';
import '../slot_time.dart';

class BookSlot implements UseCase<Booking, BookSlotParams> {
  final BookingRepository repository;
  final DateTime Function() _now;

  /// [now] is injectable so tests control the clock.
  BookSlot(this.repository, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  @override
  Future<Either<Failure, Booking>> call(BookSlotParams params) async {
    final p = params;

    if (!p.venue.isActive || !p.unit.isActive) {
      return const Left(
          ValidationFailure('This court is not accepting bookings.'));
    }
    if (!p.unit.sportIds.contains(p.sportId)) {
      return const Left(
          ValidationFailure('This court is not available for that sport.'));
    }

    // Slot length comes from the unit, so cricket's longer blocks need no
    // special case.
    final start = p.startMinutes;
    final end = start + p.unit.slotMinutes;

    if (start < p.venue.openHour * 60 || end > p.venue.closeHour * 60) {
      return const Left(
          ValidationFailure('That time is outside opening hours.'));
    }

    final startsAt = DateTime(
        p.date.year, p.date.month, p.date.day, start ~/ 60, start % 60);
    if (!startsAt.isAfter(_now())) {
      return const Left(
          ValidationFailure('You can only book a slot in the future.'));
    }

    final dateKey = SlotTime.dateKey(p.date);
    final existing = await repository.getMyBookingsOn(p.userId, dateKey);

    return existing.fold<Future<Either<Failure, Booking>>>(
      (failure) async => Left<Failure, Booking>(failure),
      (mine) async {
        final clash =
            mine.any((b) => b.isConfirmed && b.overlaps(start, end));
        if (clash) {
          return const Left<Failure, Booking>(OverlappingBookingFailure());
        }

        final startTime = SlotTime.hhmm(start);
        return repository.bookSlot(
          Booking(
            id: SlotTime.bookingId(
              venueId: p.venue.id,
              unitId: p.unit.id,
              date: dateKey,
              startTime: startTime,
            ),
            venueId: p.venue.id,
            venueName: p.venue.name,
            unitId: p.unit.id,
            unitName: p.unit.name,
            userId: p.userId,
            teamId: p.teamId,
            sportId: p.sportId,
            date: dateKey,
            startTime: startTime,
            endTime: SlotTime.hhmm(end),
            price: p.unit.pricePerHour * p.unit.slotMinutes / 60,
            status: BookingStatus.confirmed,
            notes: p.notes,
          ),
        );
      },
    );
  }
}

class BookSlotParams extends Equatable {
  final Venue venue;
  final VenueUnit unit;
  final String sportId;
  final DateTime date;
  final int startMinutes;
  final String userId;
  final String? teamId;
  final String? notes;

  const BookSlotParams({
    required this.venue,
    required this.unit,
    required this.sportId,
    required this.date,
    required this.startMinutes,
    required this.userId,
    this.teamId,
    this.notes,
  });

  @override
  List<Object?> get props =>
      [venue, unit, sportId, date, startMinutes, userId, teamId, notes];
}