import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/team_entities.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_remote_data_source.dart';

class TeamRepositoryImpl implements TeamRepository {
  final TeamRemoteDataSource remote;
  const TeamRepositoryImpl(this.remote);

  @override
  Stream<Either<Failure, List<Listing>>> watchOpenListings() =>
      _stream(remote.watchOpenListings());
  @override
  Stream<Either<Failure, List<Team>>> watchMyTeams(String captainId) =>
      _stream(remote.watchMyTeams(captainId));
  @override
  Stream<Either<Failure, List<Application>>> watchApplicants(String captainId) =>
      _stream(remote.watchApplicants(captainId));
  @override
  Stream<Either<Failure, List<Application>>> watchMyApplications(String userId) =>
      _stream(remote.watchMyApplications(userId));

  @override
  Future<Either<Failure, Unit>> createTeam(Team team) =>
      _guard(() => remote.createTeam(team));
  @override
  Future<Either<Failure, Unit>> createListing(Listing listing) =>
      _guard(() => remote.createListing(listing));
  @override
  Future<Either<Failure, Unit>> apply(Application application) =>
      _guard(() => remote.apply(application));
  @override
  Future<Either<Failure, Unit>> acceptApplicant(Application application) =>
      _guard(() => remote.acceptApplicant(application));
  @override
  Future<Either<Failure, Unit>> rejectApplicant(String applicationId) =>
      _guard(() => remote.rejectApplicant(applicationId));

  Future<Either<Failure, Unit>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Right(unit);
    } on NotFoundException {
      return const Left(NotFoundFailure('This no longer exists.'));
    } on PermissionException {
      return const Left(PermissionFailure());
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  Stream<Either<Failure, T>> _stream<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield Right<Failure, T>(value);
      }
    } on FirebaseException catch (e) {
      yield Left<Failure, T>(ServerFailure(e.message ?? 'Could not load.'));
    }
  }
}