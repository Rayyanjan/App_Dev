import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/player_entities.dart';
import '../repositories/player_repository.dart';

class AcceptInvite {
  final PlayerRepository repository;
  const AcceptInvite(this.repository);

  Future<Either<Failure, Unit>> call({
    required Invite invite,
    required String userId,
  }) async {
    if (invite.userId != userId) {
      return const Left(PermissionFailure('This invite is not yours.'));
    }
    if (invite.status != 'pending') {
      return const Left(
          ValidationFailure('This invite was already answered.'));
    }
    return repository.acceptInvite(invite);
  }
}