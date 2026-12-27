import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/venue.dart';
import '../entities/venue_unit.dart';

abstract class VenueRepository {
  /// Live list of active venues; optionally narrowed by sport on the server.
  Stream<Either<Failure, List<Venue>>> watchVenues({String? sportId});

  Future<Either<Failure, Venue>> getVenueById(String id);

  /// Active courts only (what players see).
  Stream<Either<Failure, List<VenueUnit>>> watchUnits(String venueId);

  // ---- Owner side ----

  /// All of an owner's venues, including deactivated ones.
  Stream<Either<Failure, List<Venue>>> watchOwnerVenues(String ownerId);

  /// All courts of a venue, including deactivated ones.
  Stream<Either<Failure, List<VenueUnit>>> watchAllUnits(String venueId);

  /// An empty id creates a new venue, otherwise the venue is updated.
  Future<Either<Failure, Venue>> saveVenue(Venue venue);

  Future<Either<Failure, Unit>> setVenueActive(String venueId, bool isActive);

  /// An empty id creates a new court, otherwise the court is updated.
  Future<Either<Failure, VenueUnit>> saveUnit(VenueUnit unit);

  Future<Either<Failure, Unit>> setUnitActive(
    String venueId,
    String unitId,
    bool isActive,
  );
}