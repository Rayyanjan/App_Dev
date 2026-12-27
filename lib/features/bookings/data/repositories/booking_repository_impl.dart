import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_data_source.dart';
import '../models/booking_model.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource remote;
  const BookingRepositoryImpl(this.remote);

  @override
  Stream<Either<Failure, List<Booking>>> watchBookingsForDay({
    required String venueId,
    required String unitId,
    required String date,
  }) =>
      _guardStream<List<Booking>>(
        remote
            .watchBookingsForDay(venueId: venueId, unitId: unitId, date: date)
            .map<List<Booking>>((l) => List<Booking>.of(l)),
      );

  @override
  Stream<Either<Failure, List<Booking>>> watchMyBookings(String userId) =>
      _guardStream<List<Booking>>(
        remote
            .watchMyBookings(userId)
            .map<List<Booking>>((l) => List<Booking>.of(l)),
      );

  @override
  Future<Either<Failure, List<Booking>>> getMyBookingsOn(
    String userId,
    String date,
  ) =>
      _guard<List<Booking>>(
        () async => List<Booking>.of(await remote.getMyBookingsOn(userId, date)),
      );

  @override
  Future<Either<Failure, Booking>> bookSlot(Booking booking) =>
      _guard<Booking>(() async {
        await remote.bookSlot(BookingModel.fromEntity(booking));
        return booking;
      });

  @override
  Future<Either<Failure, Unit>> cancelBooking({
    required String bookingId,
    required String userId,
  }) =>
      _guard<Unit>(() async {
        await remote.cancelBooking(bookingId: bookingId, userId: userId);
        return unit;
      });

  /// Converts data-layer exceptions into domain Failures.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on SlotTakenException {
      return const Left(SlotTakenFailure());
    } on NotFoundException {
      return const Left(NotFoundFailure('Booking not found.'));
    } on PermissionException {
      return const Left(PermissionFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  Stream<Either<Failure, T>> _guardStream<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield Right<Failure, T>(value);
      }
    } on FirebaseException catch (e) {
      yield Left<Failure, T>(
        e.code == 'permission-denied'
            ? const PermissionFailure()
            : e.code == 'unavailable'
                ? const NetworkFailure()
                : ServerFailure(e.message ?? 'Could not load bookings.'),
      );
    }
  }


    @override
  Stream<Either<Failure, List<Booking>>> watchVenueBookings(String venueId) =>
      _guardStream<List<Booking>>(
        remote
            .watchVenueBookings(venueId)
            .map<List<Booking>>((l) => List<Booking>.of(l)),
      );

  @override
  Future<Either<Failure, Unit>> cancelAsOwner(String bookingId) =>
      _guard<Unit>(() async {
        await remote.cancelAsOwner(bookingId);
        return unit;
      });
      
}