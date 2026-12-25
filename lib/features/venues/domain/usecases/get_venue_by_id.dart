import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue.dart';
import '../repositories/venue_repository.dart';

class GetVenueById implements UseCase<Venue, VenueIdParams> {
  final VenueRepository repository;
  const GetVenueById(this.repository);

  @override
  Future<Either<Failure, Venue>> call(VenueIdParams params) =>
      repository.getVenueById(params.id);
}

class VenueIdParams extends Equatable {
  final String id;
  const VenueIdParams(this.id);

  @override
  List<Object?> get props => [id];
}