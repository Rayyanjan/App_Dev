import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue.dart';
import '../repositories/venue_repository.dart';

class WatchOwnerVenues
    implements StreamUseCase<List<Venue>, OwnerIdParams> {
  final VenueRepository repository;
  const WatchOwnerVenues(this.repository);

  @override
  Stream<Either<Failure, List<Venue>>> call(OwnerIdParams params) =>
      repository.watchOwnerVenues(params.ownerId);
}

class OwnerIdParams extends Equatable {
  final String ownerId;
  const OwnerIdParams(this.ownerId);

  @override
  List<Object?> get props => [ownerId];
}