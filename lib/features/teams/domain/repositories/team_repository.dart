import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/team_entities.dart';

abstract class TeamRepository {
  Stream<Either<Failure, List<Listing>>> watchOpenListings();
  Stream<Either<Failure, List<Team>>> watchMyTeams(String captainId);
  Stream<Either<Failure, List<Application>>> watchApplicants(String captainId);
  Stream<Either<Failure, List<Application>>> watchMyApplications(String userId);

  Future<Either<Failure, Unit>> createTeam(Team team);
  Future<Either<Failure, Unit>> createListing(Listing listing);
  Future<Either<Failure, Unit>> apply(Application application);

  /// Transaction: updates roster, open spots and application together.
  Future<Either<Failure, Unit>> acceptApplicant(Application application);
  Future<Either<Failure, Unit>> rejectApplicant(String applicationId);
}