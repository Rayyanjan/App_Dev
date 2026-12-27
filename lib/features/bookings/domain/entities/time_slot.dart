import 'package:equatable/equatable.dart';
import '../slot_time.dart';

enum SlotStatus { available, booked, mine, past }

class TimeSlot extends Equatable {
  final int startMinutes;
  final int endMinutes;
  final SlotStatus status;

  const TimeSlot({
    required this.startMinutes,
    required this.endMinutes,
    required this.status,
  });

  String get startTime => SlotTime.hhmm(startMinutes);
  String get endTime => SlotTime.hhmm(endMinutes);
  bool get isBookable => status == SlotStatus.available;

  @override
  List<Object?> get props => [startMinutes, endMinutes, status];
}