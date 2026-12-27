import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';
import '../../domain/repositories/venue_repository.dart';
import '../datasources/venue_remote_data_source.dart';
import '../models/venue_model.dart';
import '../models/venue_unit_model.dart';

class VenueRepositoryImpl implements VenueRepository {
  final VenueRemoteDataSource remote;
  const VenueRepositoryImpl(this.remote);

  // ---------------- Player side ----------------

  @override
  Stream<Either<Failure, List<Venue>>> watchVenues({String? sportId}) =>
      _guardStream<List<Venue>>(
        remote
            .watchVenues(sportId: sportId)
            .map<List<Venue>>((list) => List<Venue>.of(list)),
      );

  @override
  Stream<Either<Failure, List<VenueUnit>>> watchUnits(String venueId) =>
      _guardStream<List<VenueUnit>>(
        remote
            .watchUnits(venueId)
            .map<List<VenueUnit>>((list) => List<VenueUnit>.of(list)),
      );

  @override
  Future<Either<Failure, Venue>> getVenueById(String id) =>
      _guard<Venue>(() => remote.getVenueById(id));

  // ---------------- Owner side ----------------

  @override
  Stream<Either<Failure, List<Venue>>> watchOwnerVenues(String ownerId) =>
      _guardStream<List<Venue>>(
        remote
            .watchOwnerVenues(ownerId)
            .map<List<Venue>>((list) => List<Venue>.of(list)),
      );

  @override
  Stream<Either<Failure, List<VenueUnit>>> watchAllUnits(String venueId) =>
      _guardStream<List<VenueUnit>>(
        remote
            .watchAllUnits(venueId)
            .map<List<VenueUnit>>((list) => List<VenueUnit>.of(list)),
      );

  @override
  Future<Either<Failure, Venue>> saveVenue(Venue venue) =>
      _guard<Venue>(() => remote.saveVenue(VenueModel.fromEntity(venue)));

  @override
  Future<Either<Failure, Unit>> setVenueActive(
    String venueId,
    bool isActive,
  ) =>
      _guard<Unit>(() async {
        await remote.setVenueActive(venueId, isActive);
        return unit;
      });

  @override
  Future<Either<Failure, VenueUnit>> saveUnit(VenueUnit unit) =>
      _guard<VenueUnit>(
        () => remote.saveUnit(VenueUnitModel.fromEntity(unit)),
      );

  @override
  Future<Either<Failure, Unit>> setUnitActive(
    String venueId,
    String unitId,
    bool isActive,
  ) =>
      _guard<Unit>(() async {
        await remote.setUnitActive(venueId, unitId, isActive);
        return unit;
      });

  // ---------------- Helpers ----------------

  /// Converts data-layer exceptions into domain Failures.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on NotFoundException {
      return const Left(NotFoundFailure('Venue not found.'));
    } on PermissionException {
      return const Left(PermissionFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  /// Wraps each emitted value in Right, and turns a stream error into a Left
  /// instead of letting a FirebaseException reach the UI.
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
                : ServerFailure(e.message ?? 'Could not load data.'),
      );
    }
  }
}