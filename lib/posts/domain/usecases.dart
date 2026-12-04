import 'post.dart';
import 'post_repository.dart';

class WatchPosts {
  final PostRepository repo;
  WatchPosts(this.repo);
  Stream<List<Post>> call() => repo.watchPosts();
}

class CreatePost {
  final PostRepository repo;
  CreatePost(this.repo);
  Future<void> call(Post post) => repo.createPost(post);
}

class ClaimPost {
  final PostRepository repo;
  ClaimPost(this.repo);
  Future<void> call(String postId, String userId) =>
      repo.claimPost(postId: postId, userId: userId);
}