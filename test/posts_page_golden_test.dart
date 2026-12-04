import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lost_found/posts/domain/post.dart';
import 'package:lost_found/posts/presentation/posts_cubit.dart';
import 'package:lost_found/posts/presentation/posts_page.dart';
import 'package:lost_found/theme.dart';
import 'package:mocktail/mocktail.dart';

class MockPostsCubit extends MockCubit<PostsState> implements PostsCubit {}

void main() {
  testWidgets('posts list loaded', (tester) async {
    final cubit = MockPostsCubit();
    final posts = [
      Post(
          id: '1', title: 'Blue water bottle', description: 'Left in B-12',
          category: 'Bottle', location: 'Library', authorId: 'a',
          type: PostType.lost, createdAt: DateTime(2026, 1, 1)),
      Post(
          id: '2', title: 'HP charger', description: 'Found in lab',
          category: 'Charger', location: 'CS Lab', authorId: 'b',
          type: PostType.found, createdAt: DateTime(2026, 1, 2)),
    ];
    when(() => cubit.state).thenReturn(PostsLoaded(posts));

    await tester.pumpWidget(MaterialApp(
      theme: appTheme,
      home: BlocProvider<PostsCubit>.value(
        value: cubit,
        child: const PostsView(uid: 'test-uid'),
      ),
    ));
    await expectLater(
        find.byType(PostsView), matchesGoldenFile('goldens/posts_loaded.png'));
  });
}