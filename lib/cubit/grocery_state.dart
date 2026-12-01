import 'package:equatable/equatable.dart';
import '../data/grocery_item.dart';

sealed class GroceryState extends Equatable {
  const GroceryState();
  @override
  List<Object?> get props => [];
}

class GroceryLoading extends GroceryState {}
class GroceryEmpty extends GroceryState {}

class GroceryLoaded extends GroceryState {
  const GroceryLoaded(this.items);
  final List<GroceryItem> items;
  @override
  List<Object?> get props => [items];
}

class GroceryError extends GroceryState {
  const GroceryError(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}