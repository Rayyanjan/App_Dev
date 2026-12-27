import 'package:flutter_test/flutter_test.dart';
import 'package:khelo/features/bookings/domain/entities/booking.dart';
import 'package:khelo/features/bookings/domain/entities/time_slot.dart';
import 'package:khelo/features/bookings/domain/slot_builder.dart';

Booking booking({
  String userId = 'someone',
  String start = '2100',
  String end = '2200',
  BookingStatus status = BookingStatus.confirmed,
}) =>
    Booking(
      id: 'v1_u1_20261227_$start',
      venueId: 'v1',
      venueName: 'Goal Arena',
      unitId: 'u1',
      unitName: 'Court 1',
      userId: userId,
      sportId: 'futsal',
      date: '20261227',
      startTime: start,
      endTime: end,
      price: 4000,
      status: status,
    );

void main() {
  final now = DateTime(2026, 12, 26, 10, 0);
  final tomorrow = DateTime(2026, 12, 27);

  List<TimeSlot> build({
    int slotMinutes = 60,
    DateTime? date,
    List<Booking> bookings = const [],
  }) =>
      SlotBuilder.build(
        openHour: 8,
        closeHour: 24,
        slotMinutes: slotMinutes,
        date: date ?? tomorrow,
        bookings: bookings,
        currentUserId: 'me',
        now: now,
      );

  TimeSlot slotAt(List<TimeSlot> slots, int minutes) =>
      slots.firstWhere((s) => s.startMinutes == minutes);

  test('generates one-hour slots from opening to closing', () {
    final slots = build();

    expect(slots.length, 16);
    expect(slots.first.startMinutes, 8 * 60);
    expect(slots.last.endMinutes, 24 * 60);
    expect(slots.every((s) => s.status == SlotStatus.available), true);
  });

  test('90-minute slots never run past closing time', () {
    final slots = build(slotMinutes: 90);

    expect(slots.length, 10);
    expect(slots.last.endMinutes <= 24 * 60, true);
  });

  test('marks another user booking as booked and mine as mine', () {
    final slots = build(bookings: [
      booking(), // someone else, 21:00 to 22:00
      booking(userId: 'me', start: '1800', end: '1900'),
    ]);

    expect(slotAt(slots, 21 * 60).status, SlotStatus.booked);
    expect(slotAt(slots, 18 * 60).status, SlotStatus.mine);
    expect(slotAt(slots, 20 * 60).status, SlotStatus.available);
  });

  test('cancelled bookings free the slot', () {
    final slots = build(bookings: [booking(status: BookingStatus.cancelled)]);

    expect(slotAt(slots, 21 * 60).status, SlotStatus.available);
  });

  test('slots that have already started today are marked past', () {
    final slots = build(date: DateTime(2026, 12, 26)); // today, now is 10:00

    expect(slotAt(slots, 8 * 60).status, SlotStatus.past);
    expect(slotAt(slots, 10 * 60).status, SlotStatus.past);
    expect(slotAt(slots, 11 * 60).status, SlotStatus.available);
  });
}