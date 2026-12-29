import 'package:equatable/equatable.dart';

class Locker extends Equatable {
  const Locker({required this.id, required this.number, this.bookedBy});

  final String id;
  final int number;
  final String? bookedBy;

  bool get isAvailable => bookedBy == null;

  @override
  List<Object?> get props => [id, number, bookedBy];
}