/// "abdul fc" becomes "Abdul FC". Also trims and collapses extra spaces.
String titleCase(String input) => input
    .trim()
    .split(RegExp(r'\s+'))
    .where((w) => w.isNotEmpty)
    .map((w) => w.toLowerCase() == 'fc'
        ? 'FC'
        : w[0].toUpperCase() + w.substring(1))
    .join(' ');

/// Avoids "Gulshan, Gulshan, Karachi" when the address already names the area.
String venueLocation(String area, String address) {
  if (address.isEmpty) return area;
  if (address.toLowerCase().contains(area.toLowerCase())) return address;
  return '$area, $address';
}