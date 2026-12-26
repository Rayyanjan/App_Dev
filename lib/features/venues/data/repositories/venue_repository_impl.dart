import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';
import '../../domain/repositories/venue_repository.dart';
import '../datasources/venue_remote_data_source.dart';
import 'dart:async';

class VenueRepositoryImpl implements VenueRepository {
  final VenueRemoteDataSource remote;
  const VenueRepositoryImpl(this.remote);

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
  Future<Either<Failure, Venue>> getVenueById(String id) async {
    try {
      return Right(await remote.getVenueById(id));
    } on NotFoundException {
      return const Left(NotFoundFailure('Venue not found.'));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

   /// Wraps each value in Right and turns any stream error into a Left,
  /// so no raw exception reaches the UI.
  Stream<Either<Failure, T>> _guardStream<T>(Stream<T> source) =>
      source.transform(
        StreamTransformer<T, Either<Failure, T>>.fromHandlers(
          handleData: (value, sink) => sink.add(Right<Failure, T>(value)),
          handleError: (error, stackTrace, sink) =>
              sink.add(Left<Failure, T>(_toFailure(error))),
        ),
      );

  Failure _toFailure(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'permission-denied') return const PermissionFailure();
      if (error.code == 'unavailable') return const NetworkFailure();
    }
    return const ServerFailure('Could not load data.');
  }
}