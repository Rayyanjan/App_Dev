import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/app_user.dart';

abstract class AuthRepository {
  Future<Either<Failure, AppUser>> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<Either<Failure, AppUser>> logIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> logOut();

  /// Returns null when nobody is logged in.
  Future<Either<Failure, AppUser?>> getCurrentUser();

  /// Emits the current user, or null after logout.
  Stream<Either<Failure, AppUser?>> watchAuthState();
}