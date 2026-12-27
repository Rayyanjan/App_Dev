import 'package:equatable/equatable.dart';
import '../../domain/entities/time_slot.dart';

sealed class SlotsState extends Equatable {
  const SlotsState();

  @override
  List<Object?> get props => [];
}

class SlotsLoading extends SlotsState {
  const SlotsLoading();
}

class SlotsLoaded extends SlotsState {
  final List<TimeSlot> slots;
  const SlotsLoaded(this.slots);

  @override
  List<Object?> get props => [slots];
}

class SlotsError extends SlotsState {
  final String message;
  const SlotsError(this.message);

  @override
  List<Object?> get props => [message];
}