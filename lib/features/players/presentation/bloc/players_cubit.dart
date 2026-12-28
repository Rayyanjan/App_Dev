import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/player_entities.dart';
import '../../domain/repositories/player_repository.dart';
import '../../domain/usecases/accept_invite.dart';
import '../../domain/usecases/player_usecases.dart';

import '../../../../core/error/failures.dart';

class PlayersState extends Equatable {
  final List<FreeAgent>? agents; // null while loading
  final List<Invite>? invites;
  final List<Invite> sent;
  final String? error;
  const PlayersState({
    this.agents,
    this.invites,
    this.sent = const [],
    this.error,
  });

  PlayersState copyWith({
    List<FreeAgent>? agents,
    List<Invite>? invites,
    List<Invite>? sent,
  }) =>
      PlayersState(
        agents: agents ?? this.agents,
        invites: invites ?? this.invites,
        sent: sent ?? this.sent,
      );

  @override
  List<Object?> get props => [agents, invites, sent, error];
}

class PlayersCubit extends Cubit<PlayersState> {
  final PlayerRepository repository;
  final SaveProfile saveProfile;
  final AcceptInvite acceptInvite;
  final _subs = <StreamSubscription<dynamic>>[];

  PlayersCubit({
    required this.repository,
    required this.saveProfile,
    required this.acceptInvite,
  }) : super(const PlayersState());

  void load(String userId) {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    emit(const PlayersState());
        _subs.add(repository.watchFreeAgents().listen((r) => r.fold(
          (f) => emit(PlayersState(error: f.message)),
          (a) => emit(state.copyWith(agents: a)),
        )));
    _subs.add(repository.watchMyInvites(userId).listen((r) => r.fold(
          (f) => emit(PlayersState(error: f.message)),
          (i) => emit(state.copyWith(invites: i)),
        )));
    _subs.add(repository.watchSentInvites(userId).listen((r) => r.fold(
          (f) => emit(PlayersState(error: f.message)),
          (s) => emit(state.copyWith(sent: s)),
        )));
  }

  /// Each action returns an error message, or null on success.
  Future<String?> save(FreeAgent agent) async =>
      (await saveProfile(agent)).fold((f) => f.message, (_) => null);

  Future<String?> invite(Invite invite) async =>
      (await repository.sendInvite(invite)).fold(
        (f) => f is PermissionFailure
            ? 'This player was already invited to that team.'
            : f.message,
        (_) => null,
      );

  Future<String?> answer(Invite invite, String userId,
      {required bool accept}) async {
    final result = accept
        ? await acceptInvite(invite: invite, userId: userId)
        : await repository.rejectInvite(invite);
    return result.fold((f) => f.message, (_) => null);
  }

  @override
  Future<void> close() async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    return super.close();
  }
}