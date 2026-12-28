import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/player_entities.dart';
import '../repositories/player_repository.dart';

class SaveProfile {
  final PlayerRepository repository;
  const SaveProfile(this.repository);

  Future<Either<Failure, Unit>> call(FreeAgent agent) async {
    if (agent.sportId.isEmpty || agent.role.isEmpty || agent.area.isEmpty) {
      return const Left(ValidationFailure('Sport, role and area are required.'));
    }
    return repository.saveProfile(agent);
  }
}