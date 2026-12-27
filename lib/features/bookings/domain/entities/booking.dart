import 'package:equatable/equatable.dart';
import '../slot_time.dart';

enum BookingStatus { confirmed, cancelled }

class Booking extends Equatable {
  final String id;
  final String venueId;
  final String venueName;
  final String unitId;
  final String unitName;
  final String userId;
  final String? teamId;
  final String sportId;
  final String date; // yyyyMMdd
  final String startTime; // HHmm
  final String endTime; // HHmm
  final double price;
  final BookingStatus status;
  final String? notes;

  const Booking({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.unitId,
    required this.unitName,
    required this.userId,
    required this.sportId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    required this.status,
    this.teamId,
    this.notes,
  });

  int get startMinutes => SlotTime.minutes(startTime);
  int get endMinutes => SlotTime.minutes(endTime);
  bool get isConfirmed => status == BookingStatus.confirmed;

  
  DateTime get startsAt => DateTime(
        int.parse(date.substring(0, 4)),
        int.parse(date.substring(4, 6)),
        int.parse(date.substring(6, 8)),
        startMinutes ~/ 60,
        startMinutes % 60,
      );

  /// True when this booking's time range intersects [start, end).
  bool overlaps(int start, int end) => startMinutes < end && start < endMinutes;

  @override
  List<Object?> get props => [
        id,
        venueId,
        venueName,
        unitId,
        unitName,
        userId,
        teamId,
        sportId,
        date,
        startTime,
        endTime,
        price,
        status,
        notes,
      ];
}