import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:khelo/core/error/failures.dart';
import 'package:khelo/features/players/domain/entities/player_entities.dart';
import 'package:khelo/features/players/domain/repositories/player_repository.dart';
import 'package:khelo/features/players/domain/usecases/accept_invite.dart';
import 'package:mocktail/mocktail.dart';

class MockPlayerRepository extends Mock implements PlayerRepository {}

const invite = Invite(
  teamId: 't1',
  teamName: 'Strikers',
  captainId: 'cap',
  userId: 'u2',
  userName: 'Ali',
);

void main() {
  late MockPlayerRepository repository;
  late AcceptInvite useCase;

  setUp(() {
    repository = MockPlayerRepository();
    useCase = AcceptInvite(repository);
  });

  test('invited player can accept a pending invite', () async {
    when(() => repository.acceptInvite(invite))
        .thenAnswer((_) async => const Right<Failure, Unit>(unit));

    final result = await useCase(invite: invite, userId: 'u2');

    expect(result.isRight(), true);
    verify(() => repository.acceptInvite(invite)).called(1);
  });

  test('refuses anyone else', () async {
    final result = await useCase(invite: invite, userId: 'cap');

    expect(result.isLeft(), true);
    verifyZeroInteractions(repository);
  });
}