import 'package:equatable/equatable.dart';

sealed class VenuesEvent extends Equatable {
  const VenuesEvent();

  @override
  List<Object?> get props => [];
}

/// Events that (re)open the Firestore stream. They share one handler,
/// so a new one cancels the previous subscription.
sealed class VenuesSubscriptionEvent extends VenuesEvent {
  const VenuesSubscriptionEvent();
}

class VenuesSubscribed extends VenuesSubscriptionEvent {
  const VenuesSubscribed();
}

class SportFilterChanged extends VenuesSubscriptionEvent {
  final String? sportId; // null means all sports
  const SportFilterChanged(this.sportId);

  @override
  List<Object?> get props => [sportId];
}

class SearchChanged extends VenuesEvent {
  final String query;
  const SearchChanged(this.query);

  @override
  List<Object?> get props => [query];
}

/// Values from the filter sheet. A null or empty value clears that filter.
class FilterChanged extends VenuesEvent {
  final String? area;
  final double? maxPrice;
  final Set<String> features;

  const FilterChanged({this.area, this.maxPrice, this.features = const {}});

  @override
  List<Object?> get props => [area, maxPrice, features];
}