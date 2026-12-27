import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/bookings/domain/entities/booking.dart';
import 'package:khelo/features/bookings/domain/repositories/booking_repository.dart';
import 'package:khelo/features/bookings/domain/usecases/book_slot.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/entities/venue_unit.dart';
import 'package:mocktail/mocktail.dart';

class MockBookingRepository extends Mock implements BookingRepository {}

const testVenue = Venue(
  id: 'v1',
  ownerId: 'o1',
  name: 'Goal Arena',
  area: 'DHA',
  address: '',
  description: '',
  sportIds: ['futsal'],
  features: [],
  openHour: 8,
  closeHour: 24,
  isActive: true,
  ratingAvg: 4.5,
  minPricePerHour: 4000,
);

const testUnit = VenueUnit(
  id: 'u1',
  venueId: 'v1',
  name: 'Court 1',
  sportIds: ['futsal'],
  surface: 'Turf',
  pricePerHour: 4000,
  slotMinutes: 60,
  isActive: true,
);

Booking existingBooking({
  String unitId = 'u2',
  String start = '2100',
  String end = '2200',
  BookingStatus status = BookingStatus.confirmed,
}) =>
    Booking(
      id: 'v1_${unitId}_20261227_$start',
      venueId: 'v1',
      venueName: 'Goal Arena',
      unitId: unitId,
      unitName: 'Court 2',
      userId: 'me',
      sportId: 'futsal',
      date: '20261227',
      startTime: start,
      endTime: end,
      price: 4000,
      status: status,
    );

void main() {
  late MockBookingRepository repository;
  late BookSlot useCase;

  // "Now" is 26 Dec 2026, 10:00. The slots under test are tomorrow at 21:00.
  final now = DateTime(2026, 12, 26, 10, 0);
  final tomorrow = DateTime(2026, 12, 27);

  BookSlotParams params({
    int start = 21 * 60,
    VenueUnit unit = testUnit,
    Venue venue = testVenue,
    String sportId = 'futsal',
    DateTime? date,
  }) =>
      BookSlotParams(
        venue: venue,
        unit: unit,
        sportId: sportId,
        date: date ?? tomorrow,
        startMinutes: start,
        userId: 'me',
      );

  void givenMyBookings(List<Booking> bookings) {
    when(() => repository.getMyBookingsOn('me', any())).thenAnswer(
      (_) async => Right<Failure, List<Booking>>(bookings),
    );
  }

  setUpAll(() {
    registerFallbackValue(existingBooking());
  });

  setUp(() {
    repository = MockBookingRepository();
    useCase = BookSlot(repository, now: () => now);
  });

  test('books a free future slot with a deterministic id', () async {
    givenMyBookings([]);
    when(() => repository.bookSlot(any())).thenAnswer(
      (inv) async => Right<Failure, Booking>(
          inv.positionalArguments.first as Booking),
    );

    final result = await useCase(params());

    final booking = result.getOrElse((_) => throw StateError('expected Right'));
    expect(booking.id, 'v1_u1_20261227_2100');
    expect(booking.startTime, '2100');
    expect(booking.endTime, '2200');
    expect(booking.price, 4000);
    expect(booking.userId, 'me');
    expect(booking.status, BookingStatus.confirmed);
  });

  test('passes SlotTakenFailure through when the transaction finds it taken',
      () async {
    givenMyBookings([]);
    when(() => repository.bookSlot(any())).thenAnswer(
      (_) async => const Left<Failure, Booking>(SlotTakenFailure()),
    );

    final result = await useCase(params());

    expect(result, const Left<Failure, Booking>(SlotTakenFailure()));
  });

  test('rejects a slot that overlaps my booking on another court', () async {
    givenMyBookings([existingBooking()]); // 21:00 to 22:00 on Court 2

    final result = await useCase(params());

    expect(result,
        const Left<Failure, Booking>(OverlappingBookingFailure()));
    verifyNever(() => repository.bookSlot(any()));
  });

  test('allows a back-to-back slot that only touches my booking', () async {
    givenMyBookings([existingBooking(start: '2000', end: '2100')]);
    when(() => repository.bookSlot(any())).thenAnswer(
      (inv) async => Right<Failure, Booking>(
          inv.positionalArguments.first as Booking),
    );

    final result = await useCase(params()); // 21:00 to 22:00

    expect(result.isRight(), true);
  });

  test('ignores my cancelled bookings when checking overlap', () async {
    givenMyBookings([existingBooking(status: BookingStatus.cancelled)]);
    when(() => repository.bookSlot(any())).thenAnswer(
      (inv) async => Right<Failure, Booking>(
          inv.positionalArguments.first as Booking),
    );

    final result = await useCase(params());

    expect(result.isRight(), true);
  });

  test('rejects a slot in the past without touching the repository',
      () async {
    final result = await useCase(
      params(start: 9 * 60, date: DateTime(2026, 12, 26)), // today 09:00
    );

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });

  test('rejects a slot that ends after closing time', () async {
    final result = await useCase(
      params(
        start: 22 * 60,
        venue: const Venue(
          id: 'v1',
          ownerId: 'o1',
          name: 'Goal Arena',
          area: 'DHA',
          address: '',
          description: '',
          sportIds: ['futsal'],
          features: [],
          openHour: 8,
          closeHour: 22,
          isActive: true,
          ratingAvg: 4.5,
          minPricePerHour: 4000,
        ),
      ),
    );

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });

  test('rejects a sport the court does not offer', () async {
    final result = await useCase(params(sportId: 'padel'));

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });

  test('rejects an inactive court', () async {
    final result = await useCase(
      params(
        unit: const VenueUnit(
          id: 'u1',
          venueId: 'v1',
          name: 'Court 1',
          sportIds: ['futsal'],
          surface: 'Turf',
          pricePerHour: 4000,
          slotMinutes: 60,
          isActive: false,
        ),
      ),
    );

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });
}