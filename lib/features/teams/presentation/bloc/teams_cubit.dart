import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/team_entities.dart';
import '../../domain/usecases/apply_to_listing.dart';
import '../../domain/usecases/team_usecases.dart';

class TeamsState extends Equatable {
  final List<Listing>? listings; // null while loading
  final List<Team>? myTeams;
  final String? error;
  const TeamsState({this.listings, this.myTeams, this.error});

  @override
  List<Object?> get props => [listings, myTeams, error];
}

class TeamsCubit extends Cubit<TeamsState> {
  final WatchOpenListings watchOpenListings;
  final WatchMyTeams watchMyTeams;
  final CreateTeam createTeam;
  final CreateListing createListing;
  final ApplyToListing applyToListing;
  final _subs = <StreamSubscription<dynamic>>[];

  TeamsCubit({
    required this.watchOpenListings,
    required this.watchMyTeams,
    required this.createTeam,
    required this.createListing,
    required this.applyToListing,
  }) : super(const TeamsState());

  void load(String userId) {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    emit(const TeamsState());
    _subs.add(watchOpenListings().listen((r) => r.fold(
          (f) => emit(TeamsState(error: f.message)),
          (l) => emit(TeamsState(listings: l, myTeams: state.myTeams)),
        )));
    _subs.add(watchMyTeams(userId).listen((r) => r.fold(
          (f) => emit(TeamsState(error: f.message)),
          (t) => emit(TeamsState(listings: state.listings, myTeams: t)),
        )));
  }

  /// Each action returns an error message, or null on success.
  Future<String?> addTeam(Team team) async =>
      (await createTeam(team)).fold((f) => f.message, (_) => null);

  Future<String?> addListing(Listing listing) async =>
      (await createListing(listing)).fold((f) => f.message, (_) => null);

  Future<String?> apply(Listing listing, String userId, String name) async =>
      (await applyToListing(listing: listing, userId: userId, userName: name))
          .fold((f) => f.message, (_) => null);

  @override
  Future<void> close() async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    return super.close();
  }
}