import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/symptom_log.dart';
import 'symptom_repository.dart';

class FirestoreSymptomRepository implements SymptomRepository {
  FirestoreSymptomRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _logs(String userId) =>
      _firestore.collection('symptomLogs').doc(userId).collection('logs');

  @override
  Stream<List<SymptomLog>> watchLogs(String userId) {
    return _logs(userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => SymptomLog.fromMap(document.id, document.data()),
              )
              .toList(),
        );
  }

  @override
  Stream<SymptomLog?> watchLog(String userId, String logId) {
    return _logs(userId).doc(logId).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : SymptomLog.fromMap(snapshot.id, data);
    });
  }

  @override
  Future<String> createLog(SymptomLog log) async {
    final reference = _logs(log.userId).doc();
    await reference.set({
      ...log.toMap(),
      'id': reference.id,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return reference.id;
  }

  @override
  Future<void> updateLog(SymptomLog log) {
    return _logs(log.userId).doc(log.id).update({
      ...log.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteLog(String userId, String logId) {
    return _logs(userId).doc(logId).delete();
  }
}
