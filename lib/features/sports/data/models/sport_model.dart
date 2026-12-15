import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/sport.dart';

class SportModel extends Sport {
  const SportModel({
    required super.id,
    required super.name,
    required super.playersPerTeam,
    required super.defaultSlotMinutes,
    required super.roles,
    required super.surfaces,
    required super.iconName,
  });

  factory SportModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return SportModel(
      id: doc.id,
      name: d['name'] as String? ?? doc.id,
      playersPerTeam: (d['playersPerTeam'] as num?)?.toInt() ?? 1,
      defaultSlotMinutes: (d['defaultSlotMinutes'] as num?)?.toInt() ?? 60,
      roles: List<String>.from(d['roles'] ?? const []),
      surfaces: List<String>.from(d['surfaces'] ?? const []),
      iconName: d['iconName'] as String? ?? 'sports',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'playersPerTeam': playersPerTeam,
        'defaultSlotMinutes': defaultSlotMinutes,
        'roles': roles,
        'surfaces': surfaces,
        'iconName': iconName,
      };
}