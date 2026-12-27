import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/venue.dart';
import '../../domain/usecases/save_venue.dart';

class VenueFormState extends Equatable {
  final bool saving;
  final bool saved;
  final String? error;
  const VenueFormState({this.saving = false, this.saved = false, this.error});

  @override
  List<Object?> get props => [saving, saved, error];
}

class VenueFormCubit extends Cubit<VenueFormState> {
  final SaveVenue saveVenue;
  VenueFormCubit({required this.saveVenue}) : super(const VenueFormState());

  Future<void> save(Venue venue, String userId) async {
    if (state.saving) return;
    emit(const VenueFormState(saving: true));
    final result =
        await saveVenue(SaveVenueParams(venue: venue, userId: userId));
    if (isClosed) return;
    result.fold(
      (failure) => emit(VenueFormState(error: failure.message)),
      (_) => emit(const VenueFormState(saved: true)),
    );
  }
}