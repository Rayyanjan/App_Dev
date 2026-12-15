import 'package:cloud_firestore/cloud_firestore.dart';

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
}