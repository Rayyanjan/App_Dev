import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';
import '../../domain/usecases/get_venue_by_id.dart';
import '../../domain/usecases/watch_units.dart';
import 'venue_detail_state.dart';

class VenueDetailCubit extends Cubit<VenueDetailState> {
  final GetVenueById getVenueById;
  final WatchUnits watchUnits;

  StreamSubscription? _unitsSub;

  VenueDetailCubit({required this.getVenueById, required this.watchUnits})
      : super(const VenueDetailLoading());

  Future<void> load(String venueId) async {
    emit(const VenueDetailLoading());
    await _unitsSub?.cancel();

    final venueResult = await getVenueById(VenueIdParams(venueId));
    await venueResult.fold<Future<void>>(
      (failure) async => emit(VenueDetailError(failure.message)),
      (venue) async {
        _unitsSub = watchUnits(VenueIdParams(venueId)).listen(
          (result) => result.fold(
            (failure) => emit(VenueDetailError(failure.message)),
            (units) => _onUnits(venue, units),
          ),
          onError: (_) =>
              emit(const VenueDetailError('Could not load courts.')),
        );
      },
    );
  }

  void selectSport(String sportId) {
    final s = state;
    if (s is! VenueDetailLoaded) return;
    emit(VenueDetailLoaded(
      venue: s.venue,
      units: s.units,
      selectedSportId: sportId,
      selectedUnitId: _pickUnit(s.units, sportId, s.selectedUnitId),
    ));
  }

  void selectUnit(String unitId) {
    final s = state;
    if (s is! VenueDetailLoaded) return;
    emit(VenueDetailLoaded(
      venue: s.venue,
      units: s.units,
      selectedSportId: s.selectedSportId,
      selectedUnitId: unitId,
    ));
  }

  /// Keeps the user's selection when the live unit list updates.
  void _onUnits(Venue venue, List<VenueUnit> units) {
    final s = state;
    final current = s is VenueDetailLoaded ? s : null;

    final keepSport = current?.selectedSportId;
    final sportId = (keepSport != null && venue.sportIds.contains(keepSport))
        ? keepSport
        : (venue.sportIds.isNotEmpty ? venue.sportIds.first : null);

    emit(VenueDetailLoaded(
      venue: venue,
      units: units,
      selectedSportId: sportId,
      selectedUnitId: _pickUnit(units, sportId, current?.selectedUnitId),
    ));
  }

  String? _pickUnit(List<VenueUnit> units, String? sportId, String? previous) {
    if (sportId == null) return null;
    final visible = units.where((u) => u.sportIds.contains(sportId)).toList();
    if (visible.any((u) => u.id == previous)) return previous;
    return visible.firstOrNull?.id;
  }

  @override
  Future<void> close() {
    _unitsSub?.cancel();
    return super.close();
  }
}