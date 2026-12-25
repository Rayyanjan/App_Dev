import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/venue.dart';
import '../entities/venue_filter.dart';
import '../repositories/venue_repository.dart';

class WatchVenues implements StreamUseCase<List<Venue>, WatchVenuesParams> {
  final VenueRepository repository;
  const WatchVenues(this.repository);

  @override
  Stream<Either<Failure, List<Venue>>> call(WatchVenuesParams params) {
    final f = params.filter;
    // Server filters on one field (sport); everything else is client-side.
    return repository.watchVenues(sportId: f.sportId).map(
          (result) => result.map((venues) => applyFilter(venues, f)),
        );
  }

  /// Pure function, so it is easy to unit test.
  static List<Venue> applyFilter(List<Venue> venues, VenueFilter f) {
    final q = f.query.trim().toLowerCase();
    return venues.where((v) {
      if (q.isNotEmpty &&
          !v.name.toLowerCase().contains(q) &&
          !v.area.toLowerCase().contains(q)) {
        return false;
      }
      if (f.area != null && v.area != f.area) return false;
      if (f.maxPrice != null && v.minPricePerHour > f.maxPrice!) return false;
      if (f.features.isNotEmpty && !f.features.every(v.features.contains)) {
        return false;
      }
      return true;
    }).toList();
  }
}

class WatchVenuesParams extends Equatable {
  final VenueFilter filter;
  const WatchVenuesParams(this.filter);

  @override
  List<Object?> get props => [filter];
}