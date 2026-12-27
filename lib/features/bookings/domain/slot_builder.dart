import 'entities/booking.dart';
import 'entities/time_slot.dart';

class SlotBuilder {
  SlotBuilder._();

  static List<TimeSlot> build({
    required int openHour,
    required int closeHour,
    required int slotMinutes,
    required DateTime date,
    required List<Booking> bookings,
    required String currentUserId,
    required DateTime now,
  }) {
    if (slotMinutes <= 0) return const [];

    final day = DateTime(date.year, date.month, date.day);
    final today = DateTime(now.year, now.month, now.day);
    final isPastDay = day.isBefore(today);
    final isToday = day == today;
    final nowMinutes = now.hour * 60 + now.minute;
    final confirmed = bookings.where((b) => b.isConfirmed).toList();

    final slots = <TimeSlot>[];
    for (var start = openHour * 60;
        start + slotMinutes <= closeHour * 60;
        start += slotMinutes) {
      final end = start + slotMinutes;
      final taken = confirmed.where((b) => b.overlaps(start, end)).toList();

      final SlotStatus status;
      if (taken.any((b) => b.userId == currentUserId)) {
        status = SlotStatus.mine;
      } else if (taken.isNotEmpty) {
        status = SlotStatus.booked;
      } else if (isPastDay || (isToday && start <= nowMinutes)) {
        status = SlotStatus.past;
      } else {
        status = SlotStatus.available;
      }
      slots.add(TimeSlot(startMinutes: start, endMinutes: end, status: status));
    }
    return slots;
  }
}