import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/log_in.dart';
import '../../domain/usecases/log_out.dart';
import '../../domain/usecases/sign_up.dart';
import '../../domain/usecases/watch_auth_state.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final SignUp signUpUseCase;
  final LogIn logInUseCase;
  final LogOut logOutUseCase;
  final WatchAuthState watchAuthStateUseCase;

  StreamSubscription? _authSub;

  AuthCubit({
    required this.signUpUseCase,
    required this.logInUseCase,
    required this.logOutUseCase,
    required this.watchAuthStateUseCase,
  }) : super(const AuthInitial());

  /// Called once at startup. Restores the session and keeps it in sync.
  void start() {
    _authSub?.cancel();
    _authSub = watchAuthStateUseCase(const NoParams()).listen((result) {
      result.fold(
        (failure) => emit(AuthError(failure.message)),
        (user) =>
            emit(user == null ? const Unauthenticated() : Authenticated(user)),
      );
    });
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    emit(const AuthLoading());
    final result = await signUpUseCase(
      SignUpParams(name: name, email: email, password: password, role: role),
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> logIn({required String email, required String password}) async {
    emit(const AuthLoading());
    final result = await logInUseCase(
      LogInParams(email: email, password: password),
    );
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> logOut() async {
    final result = await logOutUseCase(const NoParams());
    result.fold((failure) => emit(AuthError(failure.message)), (_) {});
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
