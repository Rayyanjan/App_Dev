import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/venue_model.dart';
import '../models/venue_unit_model.dart';

abstract class VenueRemoteDataSource {
  Stream<List<VenueModel>> watchVenues({String? sportId});
  Future<VenueModel> getVenueById(String id);
  Stream<List<VenueUnitModel>> watchUnits(String venueId);

  Stream<List<VenueModel>> watchOwnerVenues(String ownerId);
  Stream<List<VenueUnitModel>> watchAllUnits(String venueId);
  Future<VenueModel> saveVenue(VenueModel venue);
  Future<void> setVenueActive(String venueId, bool isActive);
  Future<VenueUnitModel> saveUnit(VenueUnitModel unit);
  Future<void> setUnitActive(String venueId, String unitId, bool isActive);
}

class VenueRemoteDataSourceImpl implements VenueRemoteDataSource {
  final FirebaseFirestore firestore;
  const VenueRemoteDataSourceImpl(this.firestore);

  CollectionReference<Map<String, dynamic>> get _venues =>
      firestore.collection('venues');

  CollectionReference<Map<String, dynamic>> _units(String venueId) =>
      _venues.doc(venueId).collection('units');

  // ---------------- Player side ----------------

  @override
  Stream<List<VenueModel>> watchVenues({String? sportId}) {
    Query<Map<String, dynamic>> query =
        _venues.where('isActive', isEqualTo: true);
    if (sportId != null) {
      query = query.where('sportIds', arrayContains: sportId);
    }
    return query.snapshots().map(
          (snap) => snap.docs.map(VenueModel.fromFirestore).toList(),
        );
  }

  @override
  Future<VenueModel> getVenueById(String id) async {
    try {
      final doc = await _venues.doc(id).get();
      if (!doc.exists) throw const NotFoundException();
      return VenueModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Stream<List<VenueUnitModel>> watchUnits(String venueId) {
    return _units(venueId).where('isActive', isEqualTo: true).snapshots().map(
          (snap) => snap.docs
              .map((d) => VenueUnitModel.fromFirestore(d, venueId))
              .toList(),
        );
  }

  // ---------------- Owner side ----------------

  @override
  Stream<List<VenueModel>> watchOwnerVenues(String ownerId) {
    return _venues.where('ownerId', isEqualTo: ownerId).snapshots().map(
      (snap) {
        final list = snap.docs.map(VenueModel.fromFirestore).toList();
        list.sort((a, b) => a.name.compareTo(b.name));
        return list;
      },
    );
  }

  @override
  Stream<List<VenueUnitModel>> watchAllUnits(String venueId) {
    return _units(venueId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => VenueUnitModel.fromFirestore(d, venueId))
          .toList();
      list.sort((a, b) => a.name.compareTo(b.name));
      return list;
    });
  }

  @override
  Future<VenueModel> saveVenue(VenueModel venue) async {
    final isNew = venue.id.isEmpty;
    final ref = isNew ? _venues.doc() : _venues.doc(venue.id);
    try {
      if (isNew) {
        await ref.set({
          ...venue.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        // ratingAvg and minPricePerHour are maintained elsewhere, so an
        // edit must never overwrite them with a stale value.
        final data = venue.toMap()
          ..remove('ratingAvg')
          ..remove('minPricePerHour');
        await ref.update(data);
      }
      return VenueModel.fromFirestore(await ref.get());
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> setVenueActive(String venueId, bool isActive) async {
    try {
      await _venues.doc(venueId).update({'isActive': isActive});
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<VenueUnitModel> saveUnit(VenueUnitModel unit) async {
    final units = _units(unit.venueId);
    final ref = unit.id.isEmpty ? units.doc() : units.doc(unit.id);
    try {
      await ref.set(unit.toMap());
      await _refreshMinPrice(unit.venueId);
      return VenueUnitModel.fromFirestore(await ref.get(), unit.venueId);
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  @override
  Future<void> setUnitActive(
    String venueId,
    String unitId,
    bool isActive,
  ) async {
    try {
      await _units(venueId).doc(unitId).update({'isActive': isActive});
      await _refreshMinPrice(venueId);
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  /// The venue card shows "From Rs X per hour", so the venue keeps the
  /// lowest price among its active courts. Recomputed after every court
  /// change (0 when there is no active court).
  Future<void> _refreshMinPrice(String venueId) async {
    final snap = await _units(venueId).where('isActive', isEqualTo: true).get();
    final prices = snap.docs
        .map((d) => (d.data()['pricePerHour'] as num?)?.toDouble() ?? 0)
        .where((p) => p > 0);
    final min = prices.isEmpty ? 0.0 : prices.reduce((a, b) => math.min(a, b));
    await _venues.doc(venueId).update({'minPricePerHour': min});
  }

  Exception _mapError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const PermissionException();
      case 'unavailable':
        return const NetworkException();
      default:
        return ServerException(e.message ?? 'Something went wrong.');
    }
  }
}