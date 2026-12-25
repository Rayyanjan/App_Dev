import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/venue.dart';
import '../entities/venue_unit.dart';

abstract class VenueRepository {
  /// Live list of active venues; optionally narrowed by sport on the server.
  Stream<Either<Failure, List<Venue>>> watchVenues({String? sportId});

  Future<Either<Failure, Venue>> getVenueById(String id);

  Stream<Either<Failure, List<VenueUnit>>> watchUnits(String venueId);
}