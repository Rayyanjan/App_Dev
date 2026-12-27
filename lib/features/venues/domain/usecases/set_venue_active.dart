import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/venue_repository.dart';

class SetVenueActive implements UseCase<Unit, SetVenueActiveParams> {
  final VenueRepository repository;
  const SetVenueActive(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SetVenueActiveParams params) =>
      repository.setVenueActive(params.venueId, params.isActive);
}

class SetVenueActiveParams extends Equatable {
  final String venueId;
  final bool isActive;

  const SetVenueActiveParams({required this.venueId, required this.isActive});

  @override
  List<Object?> get props => [venueId, isActive];
}