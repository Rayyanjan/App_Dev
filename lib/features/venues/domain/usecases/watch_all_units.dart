import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue_unit.dart';
import '../repositories/venue_repository.dart';
import 'get_venue_by_id.dart';

/// Owner view of a venue's courts: includes deactivated ones.
class WatchAllUnits
    implements StreamUseCase<List<VenueUnit>, VenueIdParams> {
  final VenueRepository repository;
  const WatchAllUnits(this.repository);

  @override
  Stream<Either<Failure, List<VenueUnit>>> call(VenueIdParams params) =>
      repository.watchAllUnits(params.id);
}