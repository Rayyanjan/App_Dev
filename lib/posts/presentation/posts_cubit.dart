import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../domain/post.dart';
import '../domain/post_repository.dart';
import '../domain/usecases.dart';

sealed class PostsState {}
class PostsLoading extends PostsState {}
class PostsError extends PostsState {
  final String message;
  PostsError(this.message);
}
class PostsEmpty extends PostsState {
  final String? category;
  final PostStatus status;
  PostsEmpty({this.category, this.status = PostStatus.open});
}
class PostsLoaded extends PostsState {
  final List<Post> posts; // already filtered
  final String? category;
  final PostStatus status;
  PostsLoaded(this.posts, {this.category, this.status = PostStatus.open});
}

class PostsCubit extends Cubit<PostsState> {
  final WatchPosts _watch;
  final ClaimPost _claim;
  final CreatePost _create;
  StreamSubscription<List<Post>>? _sub;
  List<Post> _all = [];
  String? _category;
  PostStatus _status = PostStatus.open;

  PostsCubit(this._watch, this._claim, this._create) : super(PostsLoading()) {
    _listen();
  }

  void _listen() {
    _sub = _watch().listen(
      (posts) {
        _all = posts;
        _apply();
      },
      onError: (e) => emit(PostsError(e.toString())),
    );
  }

  void retry() {
    emit(PostsLoading());
    _sub?.cancel();
    _listen();
  }

  void setCategory(String? c) {
    _category = c;
    _apply();
  }

  void setStatus(PostStatus s) {
    _status = s;
    _apply();
  }

  void _apply() {
    final filtered = _all
        .where((p) =>
            p.status == _status &&
            (_category == null || p.category == _category))
        .toList();
    emit(filtered.isEmpty
        ? PostsEmpty(category: _category, status: _status)
        : PostsLoaded(filtered, category: _category, status: _status));
  }

  Future<String?> claim(String postId, String userId) async {
    try {
      await _claim(postId, userId);
      return null;
    } on AlreadyClaimedException {
      return 'Someone already claimed this item.';
    } on PostNotFoundException {
      return 'This post no longer exists.';
    } catch (e) {
      return 'Could not claim: $e';
    }
  }

  Future<String?> create(Post post) async {
    try {
      await _create(post);
      return null;
    } catch (e) {
      return 'Could not post: $e';
    }
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}