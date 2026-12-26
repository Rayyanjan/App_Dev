import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';

/// Writes demo data. Safe to re-run: documents use fixed IDs.
class SeedData {
  static Future<void> seedSports(FirebaseFirestore db) async {
    final sports = <String, Map<String, dynamic>>{
      'futsal': {
        'name': 'Futsal',
        'playersPerTeam': 5,
        'defaultSlotMinutes': 60,
        'roles': ['GK', 'Defender', 'Winger', 'Pivot'],
        'surfaces': ['Turf', 'Indoor'],
        'iconName': 'sports_soccer',
      },
      'padel': {
        'name': 'Padel',
        'playersPerTeam': 2,
        'defaultSlotMinutes': 90,
        'roles': ['Left side', 'Right side'],
        'surfaces': ['Glass court'],
        'iconName': 'sports_tennis',
      },
      'pickleball': {
        'name': 'Pickleball',
        'playersPerTeam': 2,
        'defaultSlotMinutes': 60,
        'roles': ['Partner'],
        'surfaces': ['Hard court'],
        'iconName': 'sports_tennis',
      },
      'cricket': {
        'name': 'Cricket',
        'playersPerTeam': 11,
        'defaultSlotMinutes': 120,
        'roles': ['Batter', 'Bowler', 'All-rounder', 'Keeper'],
        'surfaces': ['Turf wicket', 'Nets', 'Box'],
        'iconName': 'sports_cricket',
      },
    };

    final batch = db.batch();
    sports.forEach((id, data) {
      batch.set(db.collection('sports').doc(id), data);
    });
    await batch.commit();
  }

    static Future<void> seedVenues(FirebaseFirestore db) async {
    // id, name, area, features, rating, units (sport, name, surface, price)
    const venues = [
      ('kickoff-clifton', 'Kickoff Arena', 'Clifton', ['floodlights', 'parking'], 4.5,
          [('futsal', 'Pitch 1', 'Turf', 4000), ('futsal', 'Pitch 2', 'Indoor', 4500)]),
      ('rally-dha', 'Rally Padel Club', 'DHA', ['floodlights', 'parking', 'changing_rooms'], 4.7,
          [('padel', 'Court 1', 'Glass court', 6000), ('padel', 'Court 2', 'Glass court', 6000)]),
      ('boundary-gulshan', 'Boundary Box', 'Gulshan', ['floodlights'], 4.1,
          [('cricket', 'Box 1', 'Box', 2500), ('cricket', 'Net 1', 'Nets', 1500)]),
      ('dink-pechs', 'Dink House', 'PECHS', ['changing_rooms'], 4.3,
          [('pickleball', 'Court 1', 'Hard court', 2000)]),
      ('nazimabad-sports', 'Northside Sports Hub', 'North Nazimabad', ['floodlights', 'parking'], 4.0,
          [('futsal', 'Pitch 1', 'Turf', 2800), ('cricket', 'Box 1', 'Box', 3000)]),
      ('jauhar-turf', 'Jauhar Turf', 'Gulistan-e-Jauhar', ['floodlights'], 3.9,
          [('futsal', 'Pitch 1', 'Turf', 2500)]),
      ('seaview-courts', 'Seaview Courts', 'Clifton', ['parking', 'changing_rooms'], 4.6,
          [('padel', 'Court 1', 'Glass court', 5000), ('pickleball', 'Court 2', 'Hard court', 3000)]),
      ('dha-oval', 'Phase Six Cricket Ground', 'DHA', ['floodlights', 'parking', 'changing_rooms'], 4.4,
          [('cricket', 'Main wicket', 'Turf wicket', 8000)]),
    ];
    const slotMinutes = {'futsal': 60, 'padel': 90, 'pickleball': 60, 'cricket': 120};

    final batch = db.batch();
    for (final (id, name, area, features, rating, units) in venues) {
      final venue = db.collection('venues').doc(id);
      batch.set(venue, {
        'ownerId': 'seed',
        'name': name,
        'area': area,
        'address': '$area, Karachi',
        'description': 'Demo venue in $area.',
        'sportIds': units.map((u) => u.$1).toSet().toList(),
        'features': features,
        'photoUrl': null,
        'openHour': 8,
        'closeHour': 24,
        'isActive': true,
        'ratingAvg': rating,
        'minPricePerHour': units.map((u) => u.$4).reduce(min),
      });
      for (final (i, (sport, unitName, surface, price)) in units.indexed) {
        batch.set(venue.collection('units').doc('u${i + 1}'), {
          'name': unitName,
          'sportIds': [sport],
          'surface': surface,
          'pricePerHour': price,
          'slotMinutes': slotMinutes[sport],
          'isActive': true,
        });
      }
    }
    await batch.commit();
  }
}

