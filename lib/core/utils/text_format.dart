import 'areas.dart';
import 'package:intl/intl.dart';

/// "abdul fc" becomes "Abdul FC". Also trims and collapses extra spaces.
String titleCase(String input) => input
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .map((w) => w.toLowerCase() == 'fc'
        ? 'FC'
        : w[0].toUpperCase() + w.substring(1))
    .join(' ');

/// "dha" becomes "DHA". Areas not in the list are just capitalised.
String formatArea(String input) {
  final typed = input.trim().toLowerCase();
  for (final area in karachiAreas) {
    if (area.toLowerCase() == typed) return area;
  }
  return titleCase(input);
}

/// Avoids "Gulshan, Gulshan, Karachi" when the address already names the area.
String venueLocation(String area, String address) {
  if (address.isEmpty) return area;
  if (address.toLowerCase().contains(area.toLowerCase())) return address;
  return '$area, $address';
}

/// 2500 becomes "Rs 2,500".
String formatRs(num amount) => 'Rs ${NumberFormat('#,##0').format(amount)}';