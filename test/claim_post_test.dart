import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found/posts/domain/post_repository.dart';
import 'package:lost_found/posts/domain/usecases.dart';
import 'package:mocktail/mocktail.dart';

class MockPostRepo extends Mock implements PostRepository {}

void main() {
  late MockPostRepo repo;
  late ClaimPost claim;

  setUp(() {
    repo = MockPostRepo();
    claim = ClaimPost(repo);
  });

  test('claims an open post', () async {
    when(() => repo.claimPost(postId: 'p1', userId: 'u1'))
        .thenAnswer((_) async {});
    await claim('p1', 'u1');
    verify(() => repo.claimPost(postId: 'p1', userId: 'u1')).called(1);
  });

  test('rejects an already-claimed post', () {
    when(() => repo.claimPost(postId: 'p1', userId: 'u2'))
        .thenThrow(AlreadyClaimedException());
    expect(() => claim('p1', 'u2'), throwsA(isA<AlreadyClaimedException>()));
  });
}