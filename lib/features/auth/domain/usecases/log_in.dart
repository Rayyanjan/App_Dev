import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class LogIn implements UseCase<AppUser, LogInParams> {
  final AuthRepository repository;
  const LogIn(this.repository);

  @override
  Future<Either<Failure, AppUser>> call(LogInParams params) async {
    final email = params.email.trim();

    if (email.isEmpty || params.password.isEmpty) {
      return const Left(AuthFailure('Enter your email and password.'));
    }

    return repository.logIn(email: email, password: params.password);
  }
}

class LogInParams extends Equatable {
  final String email;
  final String password;

  const LogInParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}