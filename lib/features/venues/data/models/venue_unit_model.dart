import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/venue_unit.dart';

class VenueUnitModel extends VenueUnit {
  const VenueUnitModel({
    required super.id,
    required super.venueId,
    required super.name,
    required super.sportIds,
    required super.surface,
    required super.pricePerHour,
    required super.slotMinutes,
    required super.isActive,
  });

  factory VenueUnitModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String venueId,
  ) {
    final d = doc.data() ?? {};
    return VenueUnitModel(
      id: doc.id,
      venueId: venueId,
      name: d['name'] as String? ?? '',
      sportIds: List<String>.from(d['sportIds'] ?? const []),
      surface: d['surface'] as String? ?? '',
      pricePerHour: (d['pricePerHour'] as num?)?.toDouble() ?? 0,
      slotMinutes: (d['slotMinutes'] as num?)?.toInt() ?? 60,
      isActive: d['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'sportIds': sportIds,
        'surface': surface,
        'pricePerHour': pricePerHour,
        'slotMinutes': slotMinutes,
        'isActive': isActive,
      };
}