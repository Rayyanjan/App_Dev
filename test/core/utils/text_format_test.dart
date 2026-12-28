import 'package:flutter_test/flutter_test.dart';
import 'package:khelo/core/utils/text_format.dart';

void main() {
  test('titleCase capitalises words', () {
    expect(titleCase('  abdul   fc '), 'Abdul FC');
  });

  test('venueLocation does not repeat the area', () {
    expect(venueLocation('Gulshan', 'Gulshan, Karachi'), 'Gulshan, Karachi');
    expect(venueLocation('DHA', 'Phase 6'), 'DHA, Phase 6');
  });

    test('formatRs adds thousands separators', () {
    expect(formatRs(2500), 'Rs 2,500');
  });
}