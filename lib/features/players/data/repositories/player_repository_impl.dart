import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/player_entities.dart';
import '../../domain/repositories/player_repository.dart';

import '../../../../core/utils/text_format.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  final FirebaseFirestore firestore;
  const PlayerRepositoryImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _agents =>
      firestore.collection('freeAgents');
  CollectionReference<Map<String, dynamic>> get _invites =>
      firestore.collection('invites');

  @override
  Stream<Either<Failure, List<FreeAgent>>> watchFreeAgents() =>
      _stream(_agents.snapshots().map((s) => s.docs.map((doc) {
            final d = doc.data();
            return FreeAgent(
              userId: d['userId'] as String,
              userName: titleCase(d['userName'] as String),
              sportId: d['sportId'] as String,
              role: d['role'] as String,
              area: formatArea(d['area'] as String),
            );
          }).toList()));

  @override
  Stream<Either<Failure, List<Invite>>> watchMyInvites(String userId) =>
      _watchInvites('userId', userId);

  @override
  Stream<Either<Failure, List<Invite>>> watchSentInvites(String captainId) =>
      _watchInvites('captainId', captainId);

  Stream<Either<Failure, List<Invite>>> _watchInvites(
          String field, String id) =>
      _stream(_invites.where(field, isEqualTo: id).snapshots().map(
          (s) => s.docs.map((doc) {
                final d = doc.data();
                return Invite(
                  teamId: d['teamId'] as String,
                  teamName: titleCase(d['teamName'] as String),
                  captainId: d['captainId'] as String,
                  userId: d['userId'] as String,
                  userName: titleCase(d['userName'] as String),
                  status: d['status'] as String,
                );
              }).toList()));
  @override
  Future<Either<Failure, Unit>> saveProfile(FreeAgent a) =>
      _guard(() => _agents.doc(a.id).set({
            'userId': a.userId,
            'userName': a.userName,
            'sportId': a.sportId,
            'role': a.role,
            'area': a.area,
          }));

  // A second invite to the same player is an update, which the rules refuse.
  @override
  Future<Either<Failure, Unit>> sendInvite(Invite i) =>
      _guard(() => _invites.doc(i.id).set({
            'teamId': i.teamId,
            'teamName': i.teamName,
            'captainId': i.captainId,
            'userId': i.userId,
            'userName': i.userName,
            'status': 'pending',
          }));

  @override
  Future<Either<Failure, Unit>> acceptInvite(Invite i) =>
      _guard(() => firestore.runTransaction<void>((tx) async {
            final ref = _invites.doc(i.id);
            final invite = await tx.get(ref);
            if (invite.data()?['status'] != 'pending') {
              throw FirebaseException(
                  plugin: 'khelo', message: 'This invite is no longer open.');
            }
            tx.update(firestore.collection('teams').doc(i.teamId), {
              'memberIds': FieldValue.arrayUnion([i.userId]),
            });
            tx.update(ref, {'status': 'accepted'});
          }));

  @override
  Future<Either<Failure, Unit>> rejectInvite(Invite i) =>
      _guard(() => _invites.doc(i.id).update({'status': 'rejected'}));

  Future<Either<Failure, Unit>> _guard(Future<void> Function() action) async {
    try {
      await action();
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(e.code == 'permission-denied'
          ? const PermissionFailure()
          : ServerFailure(e.message ?? 'Something went wrong.'));
    }
  }

  Stream<Either<Failure, T>> _stream<T>(Stream<T> source) async* {
    try {
      await for (final value in source) {
        yield Right<Failure, T>(value);
      }
    } on FirebaseException catch (e) {
      yield Left<Failure, T>(ServerFailure(e.message ?? 'Could not load.'));
    }
  }
}