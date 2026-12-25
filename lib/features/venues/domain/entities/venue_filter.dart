import 'package:equatable/equatable.dart';

class VenueFilter extends Equatable {
  final String query;
  final String? sportId;
  final String? area;
  final double? maxPrice;
  final String? surface;
  final Set<String> features;

  const VenueFilter({
    this.query = '',
    this.sportId,
    this.area,
    this.maxPrice,
    this.surface,
    this.features = const {},
  });

  VenueFilter copyWith({
    String? query,
    String? sportId,
    String? area,
    double? maxPrice,
    String? surface,
    Set<String>? features,
    bool clearSport = false,
    bool clearArea = false,
    bool clearMaxPrice = false,
    bool clearSurface = false,
  }) {
    return VenueFilter(
      query: query ?? this.query,
      sportId: clearSport ? null : (sportId ?? this.sportId),
      area: clearArea ? null : (area ?? this.area),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      surface: clearSurface ? null : (surface ?? this.surface),
      features: features ?? this.features,
    );
  }

  bool get isEmpty =>
      query.isEmpty &&
      sportId == null &&
      area == null &&
      maxPrice == null &&
      surface == null &&
      features.isEmpty;

  @override
  List<Object?> get props =>
      [query, sportId, area, maxPrice, surface, features];
}