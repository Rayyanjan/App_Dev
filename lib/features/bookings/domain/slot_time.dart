/// Slot times are stored as plain strings (yyyyMMdd and HHmm), never as raw
/// DateTime, which avoids time-zone bugs in slot comparisons.
class SlotTime {
  SlotTime._();

  static String dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}'
      '${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';

  /// 1260 -> "2100". 1440 (midnight close) -> "2400".
  static String hhmm(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// "2100" -> 1260.
  static int minutes(String hhmm) =>
      int.parse(hhmm.substring(0, 2)) * 60 + int.parse(hhmm.substring(2, 4));

  /// Deterministic booking ID: everyone contending for a slot hits the
  /// same Firestore document.
  static String bookingId({
    required String venueId,
    required String unitId,
    required String date,
    required String startTime,
  }) =>
      '${venueId}_${unitId}_${date}_$startTime';
}