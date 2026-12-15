import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

class SignUp implements UseCase<AppUser, SignUpParams> {
  final AuthRepository repository;
  const SignUp(this.repository);

  @override
  Future<Either<Failure, AppUser>> call(SignUpParams params) async {
    final name = params.name.trim();
    final email = params.email.trim();

    if (name.isEmpty) {
      return const Left(AuthFailure('Please enter your name.'));
    }
    if (!_emailRegex.hasMatch(email)) {
      return const Left(AuthFailure('Enter a valid email address.'));
    }
    if (params.password.length < 6) {
      return const Left(AuthFailure('Password must be at least 6 characters.'));
    }

    return repository.signUp(
      name: name,
      email: email,
      password: params.password,
      role: params.role,
    );
  }
}

class SignUpParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final UserRole role;

  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  @override
  List<Object?> get props => [name, email, password, role];
}