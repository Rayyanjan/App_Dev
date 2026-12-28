import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/team_entities.dart';
import '../../domain/usecases/accept_applicant.dart';
import '../../domain/usecases/team_usecases.dart';

class ApplicationsState extends Equatable {
  final List<Application>? requests; // null while loading
  final List<Application>? mine;
  final String? error;
  const ApplicationsState({this.requests, this.mine, this.error});

  @override
  List<Object?> get props => [requests, mine, error];
}

class ApplicationsCubit extends Cubit<ApplicationsState> {
  final WatchApplicants watchApplicants;
  final WatchMyApplications watchMyApplications;
  final AcceptApplicant acceptApplicant;
  final RejectApplicant rejectApplicant;
  final _subs = <StreamSubscription<dynamic>>[];

  ApplicationsCubit({
    required this.watchApplicants,
    required this.watchMyApplications,
    required this.acceptApplicant,
    required this.rejectApplicant,
  }) : super(const ApplicationsState());

  void load(String userId) {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    emit(const ApplicationsState());
    _subs.add(watchApplicants(userId).listen((r) => r.fold(
          (f) => emit(ApplicationsState(error: f.message)),
          (list) =>
              emit(ApplicationsState(requests: list, mine: state.mine)),
        )));
    _subs.add(watchMyApplications(userId).listen((r) => r.fold(
          (f) => emit(ApplicationsState(error: f.message)),
          (list) =>
              emit(ApplicationsState(requests: state.requests, mine: list)),
        )));
  }

  /// Returns an error message, or null on success.
  Future<String?> answer(
    Application application,
    String userId, {
    required bool accept,
  }) async {
    final result = accept
        ? await acceptApplicant(application: application, userId: userId)
        : await rejectApplicant(application: application, userId: userId);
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