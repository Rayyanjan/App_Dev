import 'package:equatable/equatable.dart';

class Team extends Equatable {
  final String id;
  final String name;
  final String sportId;
  final String area;
  final String captainId;
  final List<String> memberIds;

  const Team({
    required this.id,
    required this.name,
    required this.sportId,
    required this.area,
    required this.captainId,
    required this.memberIds,
  });

  @override
  List<Object?> get props => [id, name, sportId, area, captainId, memberIds];
}

/// A "Looking for" post by a team.
class Listing extends Equatable {
  final String id;
  final String teamId;
  final String teamName;
  final String captainId;
  final String sportId;
  final String role;
  final int openSpots;
  final String note;

  const Listing({
    required this.id,
    required this.teamId,
    required this.teamName,
    required this.captainId,
    required this.sportId,
    required this.role,
    required this.openSpots,
    this.note = '',
  });

  bool get isOpen => openSpots > 0;

  @override
  List<Object?> get props =>
      [id, teamId, teamName, captainId, sportId, role, openSpots, note];
}

enum ApplicationStatus { pending, accepted, rejected }

class Application extends Equatable {
  final String id; // {listingId}_{userId}, so nobody can apply twice
  final String listingId;
  final String teamId;
  final String teamName;
  final String captainId;
  final String userId;
  final String userName;
  final String message;
  final ApplicationStatus status;

  const Application({
    required this.id,
    required this.listingId,
    required this.teamId,
    required this.teamName,
    required this.captainId,
    required this.userId,
    required this.userName,
    this.message = '',
    this.status = ApplicationStatus.pending,
  });

  @override
  List<Object?> get props => [
        id,
        listingId,
        teamId,
        teamName,
        captainId,
        userId,
        userName,
        message,
        status,
      ];
}