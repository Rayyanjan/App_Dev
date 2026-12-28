import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/team_entities.dart';
import '../repositories/team_repository.dart';

class AcceptApplicant {
  final TeamRepository repository;
  const AcceptApplicant(this.repository);

  Future<Either<Failure, Unit>> call({
    required Application application,
    required String userId,
  }) async {
    if (application.captainId != userId) {
      return const Left(
          PermissionFailure('Only the captain can accept players.'));
    }
    if (application.status != ApplicationStatus.pending) {
      return const Left(
          ValidationFailure('This application was already answered.'));
    }
    return repository.acceptApplicant(application);
  }
}