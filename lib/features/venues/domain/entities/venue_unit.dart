import 'package:equatable/equatable.dart';

class VenueUnit extends Equatable {
  final String id;
  final String venueId;
  final String name; // "Court 2", "Net 1"
  final List<String> sportIds;
  final String surface;
  final double pricePerHour;
  final int slotMinutes;
  final bool isActive;

  const VenueUnit({
    required this.id,
    required this.venueId,
    required this.name,
    required this.sportIds,
    required this.surface,
    required this.pricePerHour,
    required this.slotMinutes,
    required this.isActive,
  });

  @override
  List<Object?> get props =>
      [id, venueId, name, sportIds, surface, pricePerHour, slotMinutes, isActive];
}