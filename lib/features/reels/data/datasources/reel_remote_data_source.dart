import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reel_assignment/features/reels/data/models/reel_model.dart';

class ReelRemoteDataSource {
  ReelRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<ReelModel>> getReels() async {
    final snapshot = await _firestore.collection('reels').get();
    return snapshot.docs.map(ReelModel.fromFirestore).toList();
  }
}
