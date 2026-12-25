import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/venue.dart';

class VenueModel extends Venue {
  const VenueModel({
    required super.id,
    required super.ownerId,
    required super.name,
    required super.area,
    required super.address,
    required super.description,
    required super.sportIds,
    required super.features,
    required super.openHour,
    required super.closeHour,
    required super.isActive,
    required super.ratingAvg,
    required super.minPricePerHour,
    super.photoUrl,
  });

  factory VenueModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return VenueModel(
      id: doc.id,
      ownerId: d['ownerId'] as String? ?? '',
      name: d['name'] as String? ?? '',
      area: d['area'] as String? ?? '',
      address: d['address'] as String? ?? '',
      description: d['description'] as String? ?? '',
      sportIds: List<String>.from(d['sportIds'] ?? const []),
      features: List<String>.from(d['features'] ?? const []),
      photoUrl: d['photoUrl'] as String?,
      openHour: (d['openHour'] as num?)?.toInt() ?? 8,
      closeHour: (d['closeHour'] as num?)?.toInt() ?? 24,
      isActive: d['isActive'] as bool? ?? true,
      ratingAvg: (d['ratingAvg'] as num?)?.toDouble() ?? 0,
      minPricePerHour: (d['minPricePerHour'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'name': name,
        'area': area,
        'address': address,
        'description': description,
        'sportIds': sportIds,
        'features': features,
        'photoUrl': photoUrl,
        'openHour': openHour,
        'closeHour': closeHour,
        'isActive': isActive,
        'ratingAvg': ratingAvg,
        'minPricePerHour': minPricePerHour,
      };
}