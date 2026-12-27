import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue.dart';
import '../entities/venue_unit.dart';
import '../repositories/venue_repository.dart';

class SaveUnit implements UseCase<VenueUnit, SaveUnitParams> {
  final VenueRepository repository;
  const SaveUnit(this.repository);

  @override
  Future<Either<Failure, VenueUnit>> call(SaveUnitParams params) async {
    final u = params.unit;
    final venue = params.venue;

    if (venue.ownerId != params.userId) {
      return const Left(
          PermissionFailure('You can only manage your own venues.'));
    }
    if (u.venueId != venue.id) {
      return const Left(
          ValidationFailure('This court belongs to a different venue.'));
    }
    if (u.name.trim().isEmpty) {
      return const Left(ValidationFailure('Enter the court name.'));
    }
    if (u.pricePerHour <= 0) {
      return const Left(ValidationFailure('Price must be more than zero.'));
    }
    if (u.slotMinutes < 15 || u.slotMinutes > 240) {
      return const Left(
          ValidationFailure('Slot length must be between 15 and 240 minutes.'));
    }
    if (u.sportIds.isEmpty) {
      return const Left(ValidationFailure('Pick at least one sport.'));
    }
    if (!u.sportIds.every(venue.sportIds.contains)) {
      return const Left(
          ValidationFailure('A court can only offer its venue\'s sports.'));
    }
    return repository.saveUnit(u);
  }
}

class SaveUnitParams extends Equatable {
  final VenueUnit unit;
  final Venue venue;
  final String userId;

  const SaveUnitParams({
    required this.unit,
    required this.venue,
    required this.userId,
  });

  @override
  List<Object?> get props => [unit, venue, userId];
}