import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/core/usecase/usecase.dart';
import 'package:khelo/features/sports/domain/entities/sport.dart';
import 'package:khelo/features/sports/domain/repositories/sport_repository.dart';
import 'package:khelo/features/sports/domain/usecases/get_sports.dart';
import 'package:mocktail/mocktail.dart';

class MockSportRepository extends Mock implements SportRepository {}

void main() {
  late MockSportRepository repository;
  late GetSports useCase;

  const futsal = Sport(
    id: 'futsal',
    name: 'Futsal',
    playersPerTeam: 5,
    defaultSlotMinutes: 60,
    roles: ['GK'],
    surfaces: ['Turf'],
    iconName: 'sports_soccer',
  );

  setUp(() {
    repository = MockSportRepository();
    useCase = GetSports(repository);
  });

  test('returns the sports from the repository', () async {
    when(() => repository.getSports())
        .thenAnswer((_) async => const Right<Failure, List<Sport>>([futsal]));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, List<Sport>>([futsal]));
    verify(() => repository.getSports()).called(1);
  });

  test('passes a failure through', () async {
    when(() => repository.getSports()).thenAnswer(
        (_) async => const Left<Failure, List<Sport>>(ServerFailure()));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, List<Sport>>(ServerFailure()));
  });
}