import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';
import '../../domain/repositories/venue_repository.dart';
import '../datasources/venue_remote_data_source.dart';

class VenueRepositoryImpl implements VenueRepository {
  final VenueRemoteDataSource remote;
  const VenueRepositoryImpl(this.remote);

  @override
  Stream<Either<Failure, List<Venue>>> watchVenues({String? sportId}) =>
      _guardStream<List<Venue>>(remote.watchVenues(sportId: sportId));

  @override
  Stream<Either<Failure, List<VenueUnit>>> watchUnits(String venueId) =>
      _guardStream<List<VenueUnit>>(remote.watchUnits(venueId));

  @override
  Future<Either<Failure, Venue>> getVenueById(String id) async {
    try {
      return Right(await remote.getVenueById(id));
    } on NotFoundException {
      return const Left(NotFoundFailure('Venue not found.'));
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