import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/error/exceptions.dart';
import '../models/sport_model.dart';

abstract class SportRemoteDataSource {
  Future<List<SportModel>> getSports();
  Future<SportModel> getSportById(String id);
}

class SportRemoteDataSourceImpl implements SportRemoteDataSource {
  final FirebaseFirestore firestore;
  const SportRemoteDataSourceImpl(this.firestore);

  @override
  Future<List<SportModel>> getSports() async {
    try {
      final snap = await firestore.collection('sports').get();
      return snap.docs.map(SportModel.fromFirestore).toList();
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not load sports.');
    }
  }

  @override
  Future<SportModel> getSportById(String id) async {
    try {
      final doc = await firestore.collection('sports').doc(id).get();
      if (!doc.exists) throw const NotFoundException();
      return SportModel.fromFirestore(doc);
    } on FirebaseException catch (e) {
      throw ServerException(e.message ?? 'Could not load the sport.');
    }
  }
}