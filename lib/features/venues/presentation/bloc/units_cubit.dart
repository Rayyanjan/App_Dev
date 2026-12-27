import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_unit.dart';
import '../../domain/usecases/get_venue_by_id.dart';
import '../../domain/usecases/save_unit.dart';
import '../../domain/usecases/set_unit_active.dart';
import '../../domain/usecases/watch_all_units.dart';

class UnitsState extends Equatable {
  final bool loading;
  final List<VenueUnit> units;
  final String? error;
  const UnitsState({this.loading = false, this.units = const [], this.error});

  @override
  List<Object?> get props => [loading, units, error];
}

class UnitsCubit extends Cubit<UnitsState> {
  final WatchAllUnits watchAllUnits;
  final SaveUnit saveUnit;
  final SetUnitActive setUnitActive;
  StreamSubscription<dynamic>? _sub;

  UnitsCubit({
    required this.watchAllUnits,
    required this.saveUnit,
    required this.setUnitActive,
  }) : super(const UnitsState(loading: true));

  Future<void> load(String venueId) async {
    await _sub?.cancel();
    emit(const UnitsState(loading: true));
    _sub = watchAllUnits(VenueIdParams(venueId)).listen(
      (result) => result.fold(
        (failure) => emit(UnitsState(error: failure.message)),
        (units) => emit(UnitsState(units: units)),
      ),
    );
  }

  /// Returns an error message, or null when the court was saved.
  Future<String?> save(VenueUnit unit, Venue venue, String userId) async {
    final result = await saveUnit(
      SaveUnitParams(unit: unit, venue: venue, userId: userId),
    );
    return result.fold((failure) => failure.message, (_) => null);
  }

  Future<String?> toggle(VenueUnit unit, bool isActive) async {
    final result = await setUnitActive(SetUnitActiveParams(
      venueId: unit.venueId,
      unitId: unit.id,
      isActive: isActive,
    ));
    return result.fold((failure) => failure.message, (_) => null);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}