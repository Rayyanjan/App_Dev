import 'package:intl/intl.dart';

/// 1260 -> "9:00 PM". 1440 (midnight close) -> "12:00 AM".
String formatMinutes(int minutes) {
  final h = (minutes ~/ 60) % 24;
  final m = minutes % 60;
  return DateFormat.jm().format(DateTime(2000, 1, 1, h, m));
}

/// "20261227" -> "Sun, 27 Dec".
String formatDateKey(String key) {
  final d = DateTime(
    int.parse(key.substring(0, 4)),
    int.parse(key.substring(4, 6)),
    int.parse(key.substring(6, 8)),
  );
  return DateFormat('EEE, d MMM').format(d);
}

/// "futsal" -> "Futsal".
String titleCase(String id) {
  if (id.isEmpty) return id;
  final spaced = id.replaceAll('_', ' ');
  return spaced[0].toUpperCase() + spaced.substring(1);
}