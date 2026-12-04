import 'package:cloud_firestore/cloud_firestore.dart';
import '../domain/post.dart';
import '../domain/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  final FirebaseFirestore _db;
  PostRepositoryImpl(this._db);

  CollectionReference<Map<String, dynamic>> get _col => _db.collection('posts');

  @override
  Stream<List<Post>> watchPosts() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(_fromDoc).toList());

  @override
  Future<void> createPost(Post p) => _col.add(_toMap(p));

  @override
  Future<void> claimPost({required String postId, required String userId}) {
    final ref = _col.doc(postId);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw PostNotFoundException();
      if (snap.data()!['status'] == 'claimed') throw AlreadyClaimedException();
      tx.update(ref, {
        'status': 'claimed',
        'claimedBy': userId,
        'claimedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}

Post _fromDoc(DocumentSnapshot<Map<String, dynamic>> d) {
  final m = d.data()!;
  return Post(
    id: d.id,
    title: m['title'] ?? '',
    description: m['description'] ?? '',
    category: m['category'] ?? 'Other',
    location: m['location'] ?? '',
    authorId: m['authorId'] ?? '',
    type: PostType.values.byName(m['type'] ?? 'lost'),
    status: PostStatus.values.byName(m['status'] ?? 'open'),
    claimedBy: m['claimedBy'],
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}

Map<String, dynamic> _toMap(Post p) => {
      'title': p.title,
      'description': p.description,
      'category': p.category,
      'location': p.location,
      'authorId': p.authorId,
      'type': p.type.name,
      'status': 'open',
      'claimedBy': null,
      'createdAt': FieldValue.serverTimestamp(),
    };