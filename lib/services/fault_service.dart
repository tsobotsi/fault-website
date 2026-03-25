import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/fault_model.dart';

class FaultService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'faults';

  Future<void> addFault(FaultModel fault) async {
    await _firestore.collection(_collection).add(fault.toMap());
  }

  Stream<List<FaultModel>> getFaults() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
          .map((doc) => FaultModel.fromMap(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<FaultModel?> getFaultById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return FaultModel.fromMap(doc.data()!, doc.id);
  }

  Future<void> updateFaultStatus(String id, String newStatus) async {
    await _firestore.collection(_collection).doc(id).update({
      'status': newStatus,
    });
  }
}