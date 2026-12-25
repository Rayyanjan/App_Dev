import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue_unit.dart';
import '../repositories/venue_repository.dart';
import 'get_venue_by_id.dart';

class WatchUnits implements StreamUseCase<List<VenueUnit>, VenueIdParams> {
  final VenueRepository repository;
  const WatchUnits(this.repository);

  @override
  Stream<Either<Failure, List<VenueUnit>>> call(VenueIdParams params) =>
      repository.watchUnits(params.id);
}