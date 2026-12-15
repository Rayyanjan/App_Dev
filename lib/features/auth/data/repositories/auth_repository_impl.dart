import 'package:fpdart/fpdart.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  const AuthRepositoryImpl(this.remote);

  @override
  Future<Either<Failure, AppUser>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) =>
      _guard(() => remote.signUp(
            name: name,
            email: email,
            password: password,
            role: role,
          ));

  @override
  Future<Either<Failure, AppUser>> logIn({
    required String email,
    required String password,
  }) =>
      _guard(() => remote.logIn(email: email, password: password));

  @override
  Future<Either<Failure, Unit>> logOut() => _guard(() async {
        await remote.logOut();
        return unit;
      });

  @override
  Future<Either<Failure, AppUser?>> getCurrentUser() =>
      _guard<AppUser?>(() => remote.getCurrentUser());

  @override
  Stream<Either<Failure, AppUser?>> watchAuthState() {
    return remote
        .watchAuthState()
        .map<Either<Failure, AppUser?>>((user) => Right(user))
        .handleError((_) => const Left<Failure, AppUser?>(ServerFailure()));
  }

  /// Converts data-layer exceptions into domain Failures, so the UI never
  /// sees a FirebaseException.
  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on NetworkException {
      return const Left(NetworkFailure());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
