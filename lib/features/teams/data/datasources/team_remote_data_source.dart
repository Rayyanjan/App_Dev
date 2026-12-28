import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/team_entities.dart';

import '../../../../core/utils/text_format.dart';


Team _team(String id, Map<String, dynamic> d) => Team(
      id: id,
      name: titleCase(d['name'] as String? ?? ''),
      sportId: d['sportId'] as String? ?? '',
      area: formatArea(d['area'] as String? ?? ''),
      captainId: d['captainId'] as String? ?? '',
      memberIds: List<String>.from(d['memberIds'] as List? ?? const []),
    );

Listing _listing(String id, Map<String, dynamic> d) => Listing(
      id: id,
      teamId: d['teamId'] as String? ?? '',
      teamName: titleCase(d['teamName'] as String? ?? ''),
      captainId: d['captainId'] as String? ?? '',
      sportId: d['sportId'] as String? ?? '',
      role: d['role'] as String? ?? '',
      openSpots: (d['openSpots'] as num?)?.toInt() ?? 0,
      note: d['note'] as String? ?? '',
    );

Application _application(String id, Map<String, dynamic> d) => Application(
      id: id,
      listingId: d['listingId'] as String? ?? '',
      teamId: d['teamId'] as String? ?? '',
      teamName: titleCase(d['teamName'] as String? ?? ''),
      captainId: d['captainId'] as String? ?? '',
      userId: d['userId'] as String? ?? '',
      userName: titleCase(d['userName'] as String? ?? ''),
      message: d['message'] as String? ?? '',
      status: ApplicationStatus.values.asNameMap()[d['status']] ??
          ApplicationStatus.pending,
    );

class TeamRemoteDataSource {
  final FirebaseFirestore firestore;
  const TeamRemoteDataSource(this.firestore);

  CollectionReference<Map<String, dynamic>> get _teams =>
      firestore.collection('teams');
  CollectionReference<Map<String, dynamic>> get _listings =>
      firestore.collection('listings');
  CollectionReference<Map<String, dynamic>> get _applications =>
      firestore.collection('applications');

  Stream<List<T>> _watch<T>(
    Query<Map<String, dynamic>> query,
    T Function(String, Map<String, dynamic>) parse,
  ) =>
      query.snapshots().map(
          (s) => s.docs.map((doc) => parse(doc.id, doc.data())).toList());

  Stream<List<Listing>> watchOpenListings() =>
      _watch(_listings.where('openSpots', isGreaterThan: 0), _listing);

  Stream<List<Team>> watchMyTeams(String captainId) =>
      _watch(_teams.where('captainId', isEqualTo: captainId), _team);

  Stream<List<Application>> watchApplicants(String captainId) => _watch(
      _applications.where('captainId', isEqualTo: captainId), _application);

  Stream<List<Application>> watchMyApplications(String userId) =>
      _watch(_applications.where('userId', isEqualTo: userId), _application);

  Future<void> createTeam(Team t) => _run(() => _teams.doc().set({
        'name': t.name,
        'sportId': t.sportId,
        'area': t.area,
        'captainId': t.captainId,
        'memberIds': t.memberIds,
      }));

  Future<void> createListing(Listing l) => _run(() => _listings.doc().set({
        'teamId': l.teamId,
        'teamName': l.teamName,
        'captainId': l.captainId,
        'sportId': l.sportId,
        'role': l.role,
        'openSpots': l.openSpots,
        'note': l.note,
      }));

  Future<void> apply(Application a) => _run(
        () => firestore.runTransaction<void>((tx) async {
          final ref = _applications.doc(a.id);
          if ((await tx.get(ref)).exists) {
            throw const ServerException('You already applied to this listing.');
          }
          tx.set(ref, {
            'listingId': a.listingId,
            'teamId': a.teamId,
            'teamName': a.teamName,
            'captainId': a.captainId,
            'userId': a.userId,
            'userName': a.userName,
            'message': a.message,
            'status': a.status.name,
          });
        }),
      );

  Future<void> acceptApplicant(Application a) => _run(
        () => firestore.runTransaction<void>((tx) async {
          final teamRef = _teams.doc(a.teamId);
          final listingRef = _listings.doc(a.listingId);
          final applicationRef = _applications.doc(a.id);

          // All reads must come before any write.
          final team = await tx.get(teamRef);
          final listing = await tx.get(listingRef);
          final application = await tx.get(applicationRef);
          if (!team.exists || !listing.exists || !application.exists) {
            throw const NotFoundException();
          }
          if (application.data()!['status'] != 'pending') {
            throw const ServerException('Already answered.');
          }
          final spots = (listing.data()!['openSpots'] as num).toInt();
          if (spots <= 0) {
            throw const ServerException('No open spots left.');
          }
          if (_team(team.id, team.data()!).memberIds.contains(a.userId)) {
            throw const ServerException('Player is already in the team.');
          }

          tx.update(teamRef, {
            'memberIds': FieldValue.arrayUnion([a.userId]),
          });
          tx.update(listingRef, {'openSpots': spots - 1});
          tx.update(applicationRef, {'status': 'accepted'});
        }),
      );

  Future<void> rejectApplicant(String id) =>
      _run(() => _applications.doc(id).update({'status': 'rejected'}));

  Future<void> _run(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw const PermissionException();
      if (e.code == 'unavailable') throw const NetworkException();
      throw ServerException(e.message ?? 'Something went wrong.');
    }
  }
}