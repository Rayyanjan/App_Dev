import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/bookings/domain/entities/booking.dart';
import 'package:khelo/features/bookings/domain/repositories/booking_repository.dart';
import 'package:khelo/features/bookings/domain/usecases/cancel_booking.dart';
import 'package:mocktail/mocktail.dart';

class MockBookingRepository extends Mock implements BookingRepository {}

Booking booking({
  String userId = 'me',
  String date = '20261227',
  BookingStatus status = BookingStatus.confirmed,
}) =>
    Booking(
      id: 'v1_u1_${date}_2100',
      venueId: 'v1',
      venueName: 'Goal Arena',
      unitId: 'u1',
      unitName: 'Court 1',
      userId: userId,
      sportId: 'futsal',
      date: date,
      startTime: '2100',
      endTime: '2200',
      price: 4000,
      status: status,
    );

void main() {
  late MockBookingRepository repository;
  late CancelBooking useCase;

  final now = DateTime(2026, 12, 26, 10, 0);

  setUp(() {
    repository = MockBookingRepository();
    useCase = CancelBooking(repository, now: () => now);
  });

  test('cancels my own upcoming booking', () async {
    when(() => repository.cancelBooking(
          bookingId: 'v1_u1_20261227_2100',
          userId: 'me',
        )).thenAnswer((_) async => const Right<Failure, Unit>(unit));

    final result = await useCase(
      CancelBookingParams(booking: booking(), userId: 'me'),
    );

    expect(result.isRight(), true);
    verify(() => repository.cancelBooking(
          bookingId: 'v1_u1_20261227_2100',
          userId: 'me',
        )).called(1);
  });

  test('refuses to cancel someone else\'s booking', () async {
    final result = await useCase(
      CancelBookingParams(booking: booking(userId: 'other'), userId: 'me'),
    );

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });

  test('refuses an already cancelled booking', () async {
    final result = await useCase(
      CancelBookingParams(
        booking: booking(status: BookingStatus.cancelled),
        userId: 'me',
      ),
    );

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });

  test('refuses a booking that has already started', () async {
    final result = await useCase(
      CancelBookingParams(booking: booking(date: '20261225'), userId: 'me'),
    );

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });
}