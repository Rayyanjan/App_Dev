import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/team_entities.dart';
import '../repositories/team_repository.dart';

class ApplyToListing {
  final TeamRepository repository;
  const ApplyToListing(this.repository);

  Future<Either<Failure, Unit>> call({
    required Listing listing,
    required String userId,
    required String userName,
    String message = '',
  }) async {
    if (listing.captainId == userId) {
      return const Left(ValidationFailure('This is your own team.'));
    }
    if (!listing.isOpen) {
      return const Left(ValidationFailure('This listing is full.'));
    }
    return repository.apply(Application(
      id: '${listing.id}_$userId',
      listingId: listing.id,
      teamId: listing.teamId,
      teamName: listing.teamName,
      captainId: listing.captainId,
      userId: userId,
      userName: userName,
      message: message.trim(),
    ));
  }
}