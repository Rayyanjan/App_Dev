import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../../venues/domain/entities/venue_unit.dart';
import '../../domain/entities/time_slot.dart';
import '../../domain/usecases/watch_slots_for_day.dart';
import 'slots_state.dart';

class SlotsCubit extends Cubit<SlotsState> {
  final WatchSlotsForDay watchSlotsForDay;
  StreamSubscription? _sub;

  SlotsCubit({required this.watchSlotsForDay}) : super(const SlotsLoading());

  /// (Re)subscribes to the live slot grid for one unit on one day.
  void watch({
    required Venue venue,
    required VenueUnit unit,
    required DateTime date,
    required String userId,
  }) {
    emit(const SlotsLoading());
    _sub?.cancel();

    // Creating the stream can throw; without this guard the grid would
    // spin forever instead of showing an error.
    final Stream<Either<Failure, List<TimeSlot>>> stream;
    try {
      stream = watchSlotsForDay(WatchSlotsParams(
        venue: venue,
        unit: unit,
        date: date,
        userId: userId,
      ));
    } catch (_) {
      emit(const SlotsError('Could not load slots.'));
      return;
    }

    _sub = stream.listen(
      (result) => result.fold(
        (failure) => emit(SlotsError(failure.message)),
        (slots) => emit(SlotsLoaded(slots)),
      ),
      onError: (_) => emit(const SlotsError('Could not load slots.')),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}