import 'package:equatable/equatable.dart';

class FreeAgent extends Equatable {
  final String userId;
  final String userName;
  final String sportId;
  final String role;
  final String area;

  const FreeAgent({
    required this.userId,
    required this.userName,
    required this.sportId,
    required this.role,
    required this.area,
  });

  String get id => '${userId}_$sportId'; // one profile per sport

  @override
  List<Object?> get props => [userId, userName, sportId, role, area];
}

class Invite extends Equatable {
  final String teamId;
  final String teamName;
  final String captainId;
  final String userId;
  final String userName;
  final String status; // pending, accepted, rejected

  const Invite({
    required this.teamId,
    required this.teamName,
    required this.captainId,
    required this.userId,
    required this.userName,
    this.status = 'pending',
  });

  String get id => '${teamId}_$userId';

  @override
  List<Object?> get props =>
      [teamId, teamName, captainId, userId, userName, status];
}