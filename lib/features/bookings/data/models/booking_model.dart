import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/booking.dart';

class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.venueId,
    required super.venueName,
    required super.unitId,
    required super.unitName,
    required super.userId,
    required super.sportId,
    required super.date,
    required super.startTime,
    required super.endTime,
    required super.price,
    required super.status,
    super.teamId,
    super.notes,
  });

  factory BookingModel.fromEntity(Booking b) => BookingModel(
        id: b.id,
        venueId: b.venueId,
        venueName: b.venueName,
        unitId: b.unitId,
        unitName: b.unitName,
        userId: b.userId,
        sportId: b.sportId,
        date: b.date,
        startTime: b.startTime,
        endTime: b.endTime,
        price: b.price,
        status: b.status,
        teamId: b.teamId,
        notes: b.notes,
      );

  factory BookingModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? {};
    return BookingModel(
      id: doc.id,
      venueId: d['venueId'] as String? ?? '',
      venueName: d['venueName'] as String? ?? '',
      unitId: d['unitId'] as String? ?? '',
      unitName: d['unitName'] as String? ?? '',
      userId: d['userId'] as String? ?? '',
      sportId: d['sportId'] as String? ?? '',
      date: d['date'] as String? ?? '',
      startTime: d['startTime'] as String? ?? '',
      endTime: d['endTime'] as String? ?? '',
      price: (d['price'] as num?)?.toDouble() ?? 0,
      status: d['status'] == 'cancelled'
          ? BookingStatus.cancelled
          : BookingStatus.confirmed,
      teamId: d['teamId'] as String?,
      notes: d['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'venueId': venueId,
        'venueName': venueName,
        'unitId': unitId,
        'unitName': unitName,
        'userId': userId,
        'teamId': teamId,
        'sportId': sportId,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'price': price,
        'status': status.name,
        'notes': notes,
      };
}