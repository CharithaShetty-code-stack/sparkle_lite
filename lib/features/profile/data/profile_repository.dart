import 'package:cloud_firestore/cloud_firestore.dart';

import 'health_profile.dart';

abstract interface class ProfileRepository {
  Stream<HealthProfile?> watchProfile(String uid);
  Future<void> saveCompletedProfile(HealthProfile profile);
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Stream<HealthProfile?> watchProfile(String uid) {
    return _firestore.collection('profiles').doc(uid).snapshots().map((
      snapshot,
    ) {
      final data = snapshot.data();
      return data == null ? null : HealthProfile.fromMap(snapshot.id, data);
    });
  }

  @override
  Future<void> saveCompletedProfile(HealthProfile profile) async {
    final batch = _firestore.batch();
    final profileRef = _firestore.collection('profiles').doc(profile.uid);
    final privacyRef = _firestore
        .collection('privacySettings')
        .doc(profile.uid);
    batch.set(profileRef, {
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    batch.set(privacyRef, {
      'hideSensitiveDashboardDetails': profile.hideSensitiveDashboardDetails,
      'useGenericNotificationText': profile.useGenericNotificationText,
      'allowDetailedNotificationText': false,
      'requireConfirmationBeforeSharing': true,
      'familyProfileAccessEnabled': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
  }
}
