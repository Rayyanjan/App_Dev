import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/venue.dart';
import '../../domain/usecases/set_venue_active.dart';
import '../../domain/usecases/watch_owner_venues.dart';

sealed class MyVenuesState extends Equatable {
  const MyVenuesState();
  @override
  List<Object?> get props => [];
}

class MyVenuesLoading extends MyVenuesState {
  const MyVenuesLoading();
}

class MyVenuesLoaded extends MyVenuesState {
  final List<Venue> venues;
  final String? actionError;
  const MyVenuesLoaded(this.venues, {this.actionError});
  @override
  List<Object?> get props => [venues, actionError];
}

class MyVenuesError extends MyVenuesState {
  final String message;
  const MyVenuesError(this.message);
  @override
  List<Object?> get props => [message];
}

class MyVenuesCubit extends Cubit<MyVenuesState> {
  final WatchOwnerVenues watchOwnerVenues;
  final SetVenueActive setVenueActive;
  StreamSubscription<dynamic>? _sub;

  MyVenuesCubit({
    required this.watchOwnerVenues,
    required this.setVenueActive,
  }) : super(const MyVenuesLoading());

  Future<void> load(String ownerId) async {
    await _sub?.cancel();
    emit(const MyVenuesLoading());
    _sub = watchOwnerVenues(OwnerIdParams(ownerId)).listen(
      (result) => result.fold(
        (failure) => emit(MyVenuesError(failure.message)),
        (venues) => emit(MyVenuesLoaded(venues)),
      ),
    );
  }

  Future<void> toggle(Venue venue, bool isActive) async {
    final result = await setVenueActive(
      SetVenueActiveParams(venueId: venue.id, isActive: isActive),
    );
    final current = state;
    result.fold(
      (failure) {
        if (!isClosed && current is MyVenuesLoaded) {
          emit(MyVenuesLoaded(current.venues, actionError: failure.message));
        }
      },
      (_) {}, // the live stream updates the list
    );
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}