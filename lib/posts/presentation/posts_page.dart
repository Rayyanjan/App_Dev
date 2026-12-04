import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/presentation/auth_cubit.dart';
import '../domain/post.dart';
import '../domain/post_repository.dart';
import '../domain/usecases.dart';
import 'create_post_page.dart';
import 'posts_cubit.dart';

class PostsPage extends StatelessWidget {
  final String uid;
  const PostsPage({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<PostRepository>();
    return BlocProvider(
      create: (_) => PostsCubit(WatchPosts(repo), ClaimPost(repo), CreatePost(repo)),
      child: PostsView(uid: uid),
    );
  }
}

class PostsView extends StatelessWidget {
  final String uid;
  const PostsView({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lost & Found'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => context.read<AuthCubit>().signOut(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('New post'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<PostsCubit>(),
              child: CreatePostPage(uid: uid),
            ),
          ),
        ),
      ),
      body: BlocBuilder<PostsCubit, PostsState>(
        builder: (context, state) {
          final (category, status) = switch (state) {
            PostsLoaded s => (s.category, s.status),
            PostsEmpty s => (s.category, s.status),
            _ => (null, PostStatus.open),
          };
          return Column(
            children: [
              _Filters(category: category, status: status),
              Expanded(
                child: switch (state) {
                  PostsLoading() =>
                    const Center(child: CircularProgressIndicator()),
                  PostsError s => Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(s.message, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => context.read<PostsCubit>().retry(),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  PostsEmpty() => const Center(
                      child: Text('No posts here yet.'),
                    ),
                  PostsLoaded s => ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: s.posts.length,
                      itemBuilder: (_, i) =>
                          PostCard(post: s.posts[i], uid: uid),
                    ),
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  final String? category;
  final PostStatus status;
  const _Filters({required this.category, required this.status});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PostsCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: DropdownButton<String?>(
              isExpanded: true,
              value: category,
              items: [
                const DropdownMenuItem(value: null, child: Text('All categories')),
                ...categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c))),
              ],
              onChanged: cubit.setCategory,
            ),
          ),
          const SizedBox(width: 12),
          SegmentedButton<PostStatus>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: PostStatus.open, label: Text('Open')),
              ButtonSegment(value: PostStatus.claimed, label: Text('Claimed')),
            ],
            selected: {status},
            onSelectionChanged: (s) => cubit.setStatus(s.first),
          ),
        ],
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  final Post post;
  final String uid;
  const PostCard({super.key, required this.post, required this.uid});

  @override
  Widget build(BuildContext context) {
    final isOpen = post.status == PostStatus.open;
    final isLost = post.type == PostType.lost;

    return Opacity(
      opacity: isOpen ? 1 : 0.5,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Chip(
                    label: Text(isLost ? 'LOST' : 'FOUND'),
                    backgroundColor:
                        isLost ? Colors.red.shade100 : Colors.blue.shade100,
                  ),
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(isOpen ? 'OPEN' : 'CLAIMED'),
                    backgroundColor:
                        isOpen ? Colors.green.shade100 : Colors.grey.shade300,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(post.title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(post.description),
              const SizedBox(height: 8),
              Text('${post.category}  •  ${post.location}',
                  style: Theme.of(context).textTheme.bodySmall),
              if (isOpen) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: () async {
                      final err =
                          await context.read<PostsCubit>().claim(post.id, uid);
                      if (err != null && context.mounted) {
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(err)));
                      }
                    },
                    child: const Text('Claim'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}