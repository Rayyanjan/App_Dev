import 'package:equatable/equatable.dart';

enum PostType { lost, found }
enum PostStatus { open, claimed }

const categories = ['ID Card', 'Bottle', 'Charger', 'Umbrella', 'Other'];

class Post extends Equatable {
  final String id, title, description, category, location, authorId;
  final PostType type;
  final PostStatus status;
  final String? claimedBy;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.location,
    required this.authorId,
    required this.type,
    this.status = PostStatus.open,
    this.claimedBy,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, title, status, claimedBy, category];
}