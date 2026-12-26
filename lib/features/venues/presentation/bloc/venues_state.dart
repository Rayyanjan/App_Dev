import 'package:equatable/equatable.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_filter.dart';

sealed class VenuesState extends Equatable {
  /// Every state carries the filter, so chips and search stay in sync.
  final VenueFilter filter;
  const VenuesState(this.filter);

  @override
  List<Object?> get props => [filter];
}

class VenuesLoading extends VenuesState {
  const VenuesLoading(super.filter);
}

class VenuesLoaded extends VenuesState {
  final List<Venue> venues;
  final List<String> areas; // options for the filter sheet

  const VenuesLoaded(super.filter, {required this.venues, required this.areas});

  @override
  List<Object?> get props => [filter, venues, areas];
}

class VenuesEmpty extends VenuesState {
  final List<String> areas;

  const VenuesEmpty(super.filter, {required this.areas});

  @override
  List<Object?> get props => [filter, areas];
}

class VenuesError extends VenuesState {
  final String message;

  const VenuesError(super.filter, this.message);

  @override
  List<Object?> get props => [filter, message];
}
