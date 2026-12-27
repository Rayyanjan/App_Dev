import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue.dart';
import '../repositories/venue_repository.dart';

class SaveVenue implements UseCase<Venue, SaveVenueParams> {
  final VenueRepository repository;
  const SaveVenue(this.repository);

  @override
  Future<Either<Failure, Venue>> call(SaveVenueParams params) async {
    final v = params.venue;

    if (v.ownerId != params.userId) {
      return const Left(
          PermissionFailure('You can only manage your own venues.'));
    }
    if (v.name.trim().isEmpty) {
      return const Left(ValidationFailure('Enter the venue name.'));
    }
    if (v.area.trim().isEmpty) {
      return const Left(ValidationFailure('Enter the area.'));
    }
    if (v.sportIds.isEmpty) {
      return const Left(ValidationFailure('Pick at least one sport.'));
    }
    if (v.openHour < 0 || v.closeHour > 24 || v.openHour >= v.closeHour) {
      return const Left(
          ValidationFailure('Closing time must be after opening time.'));
    }
    return repository.saveVenue(v);
  }
}

class SaveVenueParams extends Equatable {
  final Venue venue;
  final String userId;

  const SaveVenueParams({required this.venue, required this.userId});

  @override
  List<Object?> get props => [venue, userId];
}