import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/bookings/domain/entities/booking.dart';
import 'package:khelo/features/bookings/domain/usecases/book_slot.dart';
import 'package:khelo/features/bookings/presentation/bloc/booking_cubit.dart';
import 'package:khelo/features/bookings/presentation/bloc/booking_state.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/domain/entities/venue_unit.dart';
import 'package:mocktail/mocktail.dart';

class MockBookSlot extends Mock implements BookSlot {}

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

const testBooking = Booking(
  id: 'v1_u1_20261227_2100',
  venueId: 'v1',
  venueName: 'Goal Arena',
  unitId: 'u1',
  unitName: 'Court 1',
  userId: 'me',
  sportId: 'futsal',
  date: '20261227',
  startTime: '2100',
  endTime: '2200',
  price: 4000,
  status: BookingStatus.confirmed,
);

void main() {
  late MockBookSlot bookSlot;

  final params = BookSlotParams(
    venue: testVenue,
    unit: testUnit,
    sportId: 'futsal',
    date: DateTime(2026, 12, 27),
    startMinutes: 21 * 60,
    userId: 'me',
  );

  setUpAll(() {
    registerFallbackValue(params);
  });

  setUp(() {
    bookSlot = MockBookSlot();
  });

  blocTest<BookingCubit, BookingState>(
    'emits [InProgress, Success] when the booking succeeds',
    build: () {
      when(() => bookSlot(any())).thenAnswer(
        (_) async => const Right<Failure, Booking>(testBooking),
      );
      return BookingCubit(bookSlot: bookSlot);
    },
    act: (cubit) => cubit.book(params),
    expect: () => [const BookingInProgress(), const BookingSuccess(testBooking)],
  );

  blocTest<BookingCubit, BookingState>(
    'flags slotTaken when another user booked the slot first',
    build: () {
      when(() => bookSlot(any())).thenAnswer(
        (_) async => const Left<Failure, Booking>(SlotTakenFailure()),
      );
      return BookingCubit(bookSlot: bookSlot);
    },
    act: (cubit) => cubit.book(params),
    expect: () => [
      const BookingInProgress(),
      const BookingFailure('This slot was just booked.', slotTaken: true),
    ],
  );

  blocTest<BookingCubit, BookingState>(
    'other failures are not marked slotTaken',
    build: () {
      when(() => bookSlot(any())).thenAnswer(
        (_) async => const Left<Failure, Booking>(ValidationFailure('Nope')),
      );
      return BookingCubit(bookSlot: bookSlot);
    },
    act: (cubit) => cubit.book(params),
    expect: () => [
      const BookingInProgress(),
      const BookingFailure('Nope'),
    ],
  );
}