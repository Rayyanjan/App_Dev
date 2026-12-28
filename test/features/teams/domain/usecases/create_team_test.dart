import 'package:flutter_test/flutter_test.dart';
import 'package:khelo/features/teams/domain/entities/team_entities.dart';
import 'package:khelo/features/teams/domain/repositories/team_repository.dart';
import 'package:khelo/features/teams/domain/usecases/team_usecases.dart';
import 'package:mocktail/mocktail.dart';

class MockTeamRepository extends Mock implements TeamRepository {}

void main() {
  test('blocks a duplicate name for the same captain and sport', () async {
    final repository = MockTeamRepository();
    const team = Team(
      id: '',
      name: 'Abdul FC',
      sportId: 'futsal',
      area: 'DHA',
      captainId: 'u1',
      memberIds: ['u1'],
    );

    final result = await CreateTeam(repository)(team, existing: [team]);

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}