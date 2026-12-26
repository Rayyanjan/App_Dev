import 'package:equatable/equatable.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';

sealed class VenueDetailState extends Equatable {
  const VenueDetailState();

  @override
  List<Object?> get props => [];
}

class VenueDetailLoading extends VenueDetailState {
  const VenueDetailLoading();
}

class VenueDetailError extends VenueDetailState {
  final String message;
  const VenueDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class VenueDetailLoaded extends VenueDetailState {
  final Venue venue;
  final List<VenueUnit> units;
  final String? selectedSportId;
  final String? selectedUnitId;

  const VenueDetailLoaded({
    required this.venue,
    required this.units,
    required this.selectedSportId,
    required this.selectedUnitId,
  });

  /// Units that can host the selected sport.
  List<VenueUnit> get visibleUnits => selectedSportId == null
      ? const []
      : units.where((u) => u.sportIds.contains(selectedSportId)).toList();

  VenueUnit? get selectedUnit {
    for (final u in units) {
      if (u.id == selectedUnitId) return u;
    }
    return null;
  }

  @override
  List<Object?> get props =>
      [venue, units, selectedSportId, selectedUnitId];
}