import 'package:equatable/equatable.dart';

class Sport extends Equatable {
  final String id;
  final String name;
  final int playersPerTeam;
  final int defaultSlotMinutes;
  final List<String> roles;
  final List<String> surfaces;
  final String iconName;

  const Sport({
    required this.id,
    required this.name,
    required this.playersPerTeam,
    required this.defaultSlotMinutes,
    required this.roles,
    required this.surfaces,
    required this.iconName,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        playersPerTeam,
        defaultSlotMinutes,
        roles,
        surfaces,
        iconName,
      ];
}