import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/auth/domain/entities/app_user.dart';
import 'package:khelo/features/auth/domain/repositories/auth_repository.dart';
import 'package:khelo/features/auth/domain/usecases/log_in.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late LogIn useCase;

  const user = AppUser(
    id: 'u1',
    name: 'Ali',
    email: 'ali@test.com',
    role: UserRole.player,
  );

  setUp(() {
    repository = MockAuthRepository();
    useCase = LogIn(repository);
  });

  test('returns the user when credentials are accepted', () async {
    when(() => repository.logIn(email: 'ali@test.com', password: 'secret123'))
        .thenAnswer((_) async => Right<Failure, AppUser>(user));

    final result = await useCase(
      const LogInParams(email: ' ali@test.com ', password: 'secret123'),
    );

    expect(result, Right<Failure, AppUser>(user));
  });

  test('returns AuthFailure when the repository rejects the login', () async {
    when(() => repository.logIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenAnswer((_) async => const Left<Failure, AppUser>(
        AuthFailure('Incorrect email or password.')));

    final result = await useCase(
      const LogInParams(email: 'ali@test.com', password: 'wrong'),
    );

    expect(
      result,
      const Left<Failure, AppUser>(AuthFailure('Incorrect email or password.')),
    );
  });

  test('rejects empty fields without calling the repository', () async {
    final result = await useCase(const LogInParams(email: '', password: ''));

    expect(result.isLeft(), true);
    verifyNoMoreInteractions(repository);
  });
}