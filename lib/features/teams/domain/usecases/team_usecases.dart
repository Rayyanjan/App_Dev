import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/team_entities.dart';
import '../repositories/team_repository.dart';

class WatchOpenListings {
  final TeamRepository repository;
  const WatchOpenListings(this.repository);
  Stream<Either<Failure, List<Listing>>> call() =>
      repository.watchOpenListings();
}

class WatchMyTeams {
  final TeamRepository repository;
  const WatchMyTeams(this.repository);
  Stream<Either<Failure, List<Team>>> call(String captainId) =>
      repository.watchMyTeams(captainId);
}

class CreateTeam {
  final TeamRepository repository;
  const CreateTeam(this.repository);

  Future<Either<Failure, Unit>> call(
    Team team, {
    List<Team> existing = const [],
  }) async {
    if (team.name.trim().isEmpty ||
        team.sportId.isEmpty ||
        team.area.trim().isEmpty) {
      return const Left(ValidationFailure('Name, sport and area are required.'));
    }
    final name = team.name.trim().toLowerCase();
    final duplicate = existing.any((t) =>
        t.captainId == team.captainId &&
        t.sportId == team.sportId &&
        t.name.trim().toLowerCase() == name);
    if (duplicate) {
      return const Left(
          ValidationFailure('You already have this team for this sport.'));
    }
    return repository.createTeam(team);
  }
}

class CreateListing {
  final TeamRepository repository;
  const CreateListing(this.repository);

  Future<Either<Failure, Unit>> call(Listing listing) async {
    if (listing.role.isEmpty || listing.openSpots < 1) {
      return const Left(ValidationFailure('Pick a role and at least one spot.'));
    }
    return repository.createListing(listing);
  }
}

class WatchApplicants {
  final TeamRepository repository;
  const WatchApplicants(this.repository);
  Stream<Either<Failure, List<Application>>> call(String captainId) =>
      repository.watchApplicants(captainId);
}

class WatchMyApplications {
  final TeamRepository repository;
  const WatchMyApplications(this.repository);
  Stream<Either<Failure, List<Application>>> call(String userId) =>
      repository.watchMyApplications(userId);
}

class RejectApplicant {
  final TeamRepository repository;
  const RejectApplicant(this.repository);

  Future<Either<Failure, Unit>> call({
    required Application application,
    required String userId,
  }) async {
    if (application.captainId != userId) {
      return const Left(
          PermissionFailure('Only the captain can reject players.'));
    }
    return repository.rejectApplicant(application.id);
  }
}