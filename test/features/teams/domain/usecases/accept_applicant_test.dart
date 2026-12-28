import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/teams/domain/entities/team_entities.dart';
import 'package:khelo/features/teams/domain/repositories/team_repository.dart';
import 'package:khelo/features/teams/domain/usecases/accept_applicant.dart';
import 'package:mocktail/mocktail.dart';

class MockTeamRepository extends Mock implements TeamRepository {}

const application = Application(
  id: 'l1_u2',
  listingId: 'l1',
  teamId: 't1',
  teamName: 'Strikers',
  captainId: 'cap',
  userId: 'u2',
  userName: 'Ali',
);

void main() {
  late MockTeamRepository repository;
  late AcceptApplicant useCase;

  setUp(() {
    repository = MockTeamRepository();
    useCase = AcceptApplicant(repository);
  });

  test('captain can accept a pending application', () async {
    when(() => repository.acceptApplicant(application))
        .thenAnswer((_) async => const Right<Failure, Unit>(unit));

    final result = await useCase(application: application, userId: 'cap');

    expect(result.isRight(), true);
    verify(() => repository.acceptApplicant(application)).called(1);
  });

  test('refuses anyone who is not the captain', () async {
    final result = await useCase(application: application, userId: 'u2');

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });
}