import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/venue_model.dart';
import '../models/venue_unit_model.dart';
import 'package:flutter/foundation.dart';

abstract class VenueRemoteDataSource {
  Stream<List<VenueModel>> watchVenues({String? sportId});
  Future<VenueModel> getVenueById(String id);
  Stream<List<VenueUnitModel>> watchUnits(String venueId);
}

class VenueRemoteDataSourceImpl implements VenueRemoteDataSource {
  final FirebaseFirestore firestore;
  const VenueRemoteDataSourceImpl(this.firestore);

  @override
  Stream<List<VenueModel>> watchVenues({String? sportId}) {
    Query<Map<String, dynamic>> query =
        firestore.collection('venues').where('isActive', isEqualTo: true);
    if (sportId != null) {
      query = query.where('sportIds', arrayContains: sportId);
    }
        debugPrint('venues: listening, sport=$sportId');
    return query.snapshots().map((snap) {
      debugPrint(
        'venues: got ${snap.docs.length}, fromCache=${snap.metadata.isFromCache}',
      );
      return snap.docs.map(VenueModel.fromFirestore).toList();
    });
  }

  @override
  Future<VenueModel> getVenueById(String id) async {
    try {
      final doc = await firestore.collection('venues').doc(id).get();
      if (!doc.exists) throw const NotFoundException();
      return VenueModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not load the venue.');
    }
  }

  @override
  Stream<List<VenueUnitModel>> watchUnits(String venueId) {
    return firestore
        .collection('venues')
        .doc(venueId)
        .collection('units')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => VenueUnitModel.fromFirestore(d, venueId))
            .toList());
  }
}