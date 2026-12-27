import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/venue_repository.dart';

class SetUnitActive implements UseCase<Unit, SetUnitActiveParams> {
  final VenueRepository repository;
  const SetUnitActive(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SetUnitActiveParams params) =>
      repository.setUnitActive(
        params.venueId,
        params.unitId,
        params.isActive,
      );
}

class SetUnitActiveParams extends Equatable {
  final String venueId;
  final String unitId;
  final bool isActive;

  const SetUnitActiveParams({
    required this.venueId,
    required this.unitId,
    required this.isActive,
  });

  @override
  List<Object?> get props => [venueId, unitId, isActive];
}