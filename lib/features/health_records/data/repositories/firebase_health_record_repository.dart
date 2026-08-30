import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/health_record.dart';
import 'health_record_repository.dart';

class FirebaseHealthRecordRepository implements HealthRecordRepository {
  FirebaseHealthRecordRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  CollectionReference<Map<String, dynamic>> _records(String userId) =>
      _firestore.collection('healthRecords').doc(userId).collection('records');

  @override
  Stream<List<HealthRecord>> watchRecords(String userId) {
    return _records(userId)
        .orderBy('recordDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    HealthRecord.fromMap(document.id, document.data()),
              )
              .toList(),
        );
  }

  @override
  Stream<HealthRecord?> watchRecord(String userId, String recordId) {
    return _records(userId).doc(recordId).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : HealthRecord.fromMap(snapshot.id, data);
    });
  }

  @override
  Future<String> uploadRecord(
    HealthRecordDraft draft, {
    required void Function(UploadStage stage, double? progress) onProgress,
  }) async {
    onProgress(UploadStage.preparing, null);
    final document = _records(draft.userId).doc();
    final safeName = _safeFileName(draft.file.name);
    final storagePath =
        'healthRecords/${draft.userId}/${document.id}/$safeName';
    final storageReference = _storage.ref(storagePath);
    var uploaded = false;
    StreamSubscription<TaskSnapshot>? subscription;

    try {
      final task = storageReference.putData(
        draft.file.bytes,
        SettableMetadata(contentType: draft.file.mimeType),
      );
      subscription = task.snapshotEvents.listen((snapshot) {
        final total = snapshot.totalBytes;
        onProgress(
          UploadStage.uploading,
          total == 0 ? null : snapshot.bytesTransferred / total,
        );
      });
      await task;
      uploaded = true;
      final url = await storageReference.getDownloadURL();
      onProgress(UploadStage.saving, null);
      final record = HealthRecord(
        id: document.id,
        userId: draft.userId,
        title: draft.title,
        recordType: draft.recordType,
        recordDate: draft.recordDate,
        doctorOrClinicName: draft.doctorOrClinicName,
        notes: draft.notes,
        fileName: draft.file.name,
        fileUrl: url,
        storagePath: storagePath,
        mimeType: draft.file.mimeType,
        fileSize: draft.file.size,
        uploadStatus: HealthRecordUploadStatus.uploaded,
      );
      await document.set({
        ...record.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return document.id;
    } catch (_) {
      if (uploaded) {
        try {
          await storageReference.delete();
        } catch (_) {
          // Best-effort cleanup; the original upload error remains authoritative.
        }
      }
      rethrow;
    } finally {
      await subscription?.cancel();
    }
  }

  @override
  Future<void> deleteRecord(HealthRecord record) async {
    try {
      await _storage.ref(record.storagePath).delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') rethrow;
    }
    await _records(record.userId).doc(record.id).delete();
  }

  String _safeFileName(String name) {
    final sanitized = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return sanitized.isEmpty ? 'health-record' : sanitized;
  }
}
