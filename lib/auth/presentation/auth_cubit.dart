import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/auth_domain.dart';

sealed class AuthState {}
class AuthLoading extends AuthState {}
class Unauthenticated extends AuthState {}
class Authenticated extends AuthState {
  final String uid;
  Authenticated(this.uid);
}
class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repo;
  StreamSubscription<String?>? _sub;

  AuthCubit(this.repo) : super(AuthLoading()) {
    _sub = repo.authChanges().listen(
        (uid) => emit(uid == null ? Unauthenticated() : Authenticated(uid)));
  }

  Future<void> signIn(String email, String password) =>
      _run(() => repo.signIn(email.trim(), password));

  Future<void> signUp(String email, String password) =>
      _run(() => repo.signUp(email.trim(), password));

  Future<void> signOut() => repo.signOut();

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action(); 
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}