import 'package:equatable/equatable.dart';

class GroceryItem extends Equatable {
  const GroceryItem({
    this.id,
    required this.name,
    required this.quantity,
    required this.category,
    this.bought = false,
  });

  final int? id;
  final String name;
  final int quantity;
  final String category;
  final bool bought;

  GroceryItem copyWith({int? id, String? name, int? quantity, String? category, bool? bought}) =>
      GroceryItem(
        id: id ?? this.id,
        name: name ?? this.name,
        quantity: quantity ?? this.quantity,
        category: category ?? this.category,
        bought: bought ?? this.bought,
      );

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'quantity': quantity,
        'category': category,
        'bought': bought ? 1 : 0,
      };

  factory GroceryItem.fromMap(Map<String, Object?> m) => GroceryItem(
        id: m['id'] as int,
        name: m['name'] as String,
        quantity: m['quantity'] as int,
        category: m['category'] as String,
        bought: (m['bought'] as int) == 1,
      );

  @override
  List<Object?> get props => [id, name, quantity, category, bought];
}