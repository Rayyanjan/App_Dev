import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/player_entities.dart';

abstract class PlayerRepository {
  Stream<Either<Failure, List<FreeAgent>>> watchFreeAgents();
  Stream<Either<Failure, List<Invite>>> watchMyInvites(String userId);
  Future<Either<Failure, Unit>> saveProfile(FreeAgent agent);
  Future<Either<Failure, Unit>> sendInvite(Invite invite);
  Future<Either<Failure, Unit>> acceptInvite(Invite invite);
  Future<Either<Failure, Unit>> rejectInvite(Invite invite);
  Stream<Either<Failure, List<Invite>>> watchSentInvites(String captainId);
}