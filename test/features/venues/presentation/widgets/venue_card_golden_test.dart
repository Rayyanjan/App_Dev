@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khelo/features/venues/domain/entities/venue.dart';
import 'package:khelo/features/venues/presentation/widgets/venue_card.dart';

void main() {
  testWidgets('VenueCard matches the golden image', (tester) async {
    const venue = Venue(
      id: 'v1',
      ownerId: 'o1',
      name: 'Goal Arena',
      area: 'DHA',
      address: '',
      description: '',
      sportIds: ['futsal', 'cricket'],
      features: [],
      openHour: 8,
      closeHour: 24,
      isActive: true,
      ratingAvg: 4.5,
      minPricePerHour: 4000,
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true),
        home: const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: 360,
                            child: VenueCard(
                venue: venue,
                sportNames: {'futsal': 'Futsal', 'cricket': 'Cricket'},
                sportIcons: {
                  'futsal': 'sports_soccer',
                  'cricket': 'sports_cricket',
                },
              ),
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(VenueCard),
      matchesGoldenFile('goldens/venue_card.png'),
    );
  });
}