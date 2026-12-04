include import 'post.dart';

class AlreadyClaimedException implements Exception {}
class PostNotFoundException implements Exception {}

abstract class PostRepository {
  Stream<List<Post>> watchPosts();
  Future<void> createPost(Post post);
  Future<void> claimPost({required String postId, required String userId});
}