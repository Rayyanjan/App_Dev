import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/auth/domain/entities/app_user.dart';
import 'package:khelo/features/auth/domain/repositories/auth_repository.dart';
import 'package:khelo/features/auth/domain/usecases/sign_up.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repository;
  late SignUp useCase;

  const user = AppUser(
    id: 'u1',
    name: 'Ali',
    email: 'ali@test.com',
    role: UserRole.player,
  );

  const validParams = SignUpParams(
    name: 'Ali',
    email: 'ali@test.com',
    password: 'secret123',
    role: UserRole.player,
  );

    setUpAll(() {
    registerFallbackValue(UserRole.player);
  });

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignUp(repository);
  });

  setUp(() {
    repository = MockAuthRepository();
    useCase = SignUp(repository);
  });

  test('returns the user when the repository succeeds', () async {
    when(() => repository.signUp(
          name: 'Ali',
          email: 'ali@test.com',
          password: 'secret123',
          role: UserRole.player,
        )).thenAnswer((_) async => Right<Failure, AppUser>(user));

    final result = await useCase(validParams);

    expect(result, Right<Failure, AppUser>(user));
    verify(() => repository.signUp(
          name: 'Ali',
          email: 'ali@test.com',
          password: 'secret123',
          role: UserRole.player,
        )).called(1);
  });

  test('passes the repository failure through', () async {
    when(() => repository.signUp(
          name: any(named: 'name'),
          email: any(named: 'email'),
          password: any(named: 'password'),
          role: any(named: 'role'),
        )).thenAnswer((_) async =>
        const Left<Failure, AppUser>(AuthFailure('Email already in use.')));

    final result = await useCase(validParams);

    expect(result, const Left<Failure, AppUser>(AuthFailure('Email already in use.')));
  });

  test('rejects an empty name without calling the repository', () async {
    final result = await useCase(const SignUpParams(
      name: '   ',
      email: 'ali@test.com',
      password: 'secret123',
      role: UserRole.player,
    ));

    expect(result.isLeft(), true);
    verifyNoMoreInteractions(repository);
  });

  test('rejects an invalid email without calling the repository', () async {
    final result = await useCase(const SignUpParams(
      name: 'Ali',
      email: 'not-an-email',
      password: 'secret123',
      role: UserRole.player,
    ));

    expect(result.isLeft(), true);
    verifyNoMoreInteractions(repository);
  });

  test('rejects a password shorter than 6 characters', () async {
    final result = await useCase(const SignUpParams(
      name: 'Ali',
      email: 'ali@test.com',
      password: '123',
      role: UserRole.player,
    ));

    expect(result.isLeft(), true);
    verifyNoMoreInteractions(repository);
  });
}