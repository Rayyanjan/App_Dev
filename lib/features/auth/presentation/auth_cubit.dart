import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/auth_repository.dart';

class AuthState extends Equatable {
  const AuthState({this.loading = false, this.uid, this.error});
  final bool loading;
  final String? uid;
  final String? error;

  @override
  List<Object?> get props => [loading, uid, error];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.repository) : super(const AuthState(loading: true)) {
    _sub = repository.uidChanges.listen((uid) => emit(AuthState(uid: uid)));
  }

  final AuthRepository repository;
  late final StreamSubscription<String?> _sub;

  Future<void> signIn(String email, String password) =>
      _try(() => repository.signIn(email, password));

  Future<void> signUp(String email, String password) =>
      _try(() => repository.signUp(email, password));

  Future<void> signOut() => repository.signOut();

  Future<void> _try(Future<void> Function() action) async {
    emit(const AuthState(loading: true));
    try {
      await action();
    } on AuthException catch (e) {
      emit(AuthState(error: e.message));
    }
  }

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}