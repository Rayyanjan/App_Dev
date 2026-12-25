import 'package:equatable/equatable.dart';

class Venue extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final String area;
  final String address;
  final String description;
  final List<String> sportIds;
  final List<String> features; // floodlights, parking, changing_rooms
  final String? photoUrl;
  final int openHour; // 0-23
  final int closeHour; // 1-24
  final bool isActive;
  final double ratingAvg;
  final double minPricePerHour;

  const Venue({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.area,
    required this.address,
    required this.description,
    required this.sportIds,
    required this.features,
    required this.openHour,
    required this.closeHour,
    required this.isActive,
    required this.ratingAvg,
    required this.minPricePerHour,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [
        id,
        ownerId,
        name,
        area,
        address,
        description,
        sportIds,
        features,
        photoUrl,
        openHour,
        closeHour,
        isActive,
        ratingAvg,
        minPricePerHour,
      ];
}