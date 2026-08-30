import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/data/local_store.dart';
import '../models/health_record.dart';
import 'health_record_repository.dart';

class LocalHealthRecordRepository implements HealthRecordRepository {
  LocalHealthRecordRepository(this._store);
  static const _key = 'sparkle.records';
  final LocalStore _store;
  final _changes = StreamController<void>.broadcast();

  List<HealthRecord> _read(String userId) => _store.readList(_key).map((map) {
    T parse<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((item) => item.name == name).firstOrNull ?? fallback;
    return HealthRecord(
      id: map['id'] as String,
      userId: userId,
      title: map['title'] as String,
      recordType: parse(
        HealthRecordType.values,
        map['recordType'] as String?,
        HealthRecordType.other,
      ),
      recordDate: DateTime.parse(map['recordDate'] as String),
      doctorOrClinicName: map['doctorOrClinicName'] as String?,
      notes: map['notes'] as String?,
      fileName: map['fileName'] as String,
      fileUrl: map['fileUrl'] as String? ?? '',
      storagePath: map['storagePath'] as String? ?? '',
      mimeType: map['mimeType'] as String? ?? 'application/octet-stream',
      fileSize: map['fileSize'] as int? ?? 0,
      uploadStatus: HealthRecordUploadStatus.uploaded,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
    );
  }).toList()..sort((a, b) => b.recordDate.compareTo(a.recordDate));
  Map<String, dynamic> _map(HealthRecord item) => {
    'id': item.id,
    'title': item.title,
    'recordType': item.recordType.name,
    'recordDate': item.recordDate.toIso8601String(),
    'doctorOrClinicName': item.doctorOrClinicName,
    'notes': item.notes,
    'fileName': item.fileName,
    'fileUrl': item.fileUrl,
    'storagePath': item.storagePath,
    'mimeType': item.mimeType,
    'fileSize': item.fileSize,
    'createdAt': (item.createdAt ?? DateTime.now()).toIso8601String(),
  };
  Future<void> _write(List<HealthRecord> records) async {
    await _store.writeList(_key, records.map(_map).toList());
    _changes.add(null);
  }

  @override
  Stream<List<HealthRecord>> watchRecords(String userId) async* {
    yield _read(userId);
    await for (final _ in _changes.stream) {
      yield _read(userId);
    }
  }

  @override
  Stream<HealthRecord?> watchRecord(String userId, String recordId) =>
      watchRecords(userId).map(
        (records) => records.where((item) => item.id == recordId).firstOrNull,
      );
  @override
  Future<String> uploadRecord(
    HealthRecordDraft draft, {
    required void Function(UploadStage stage, double? progress) onProgress,
  }) async {
    onProgress(UploadStage.preparing, null);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    onProgress(UploadStage.uploading, .55);
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final id = const Uuid().v4();
    final record = HealthRecord(
      id: id,
      userId: draft.userId,
      title: draft.title,
      recordType: draft.recordType,
      recordDate: draft.recordDate,
      doctorOrClinicName: draft.doctorOrClinicName,
      notes: draft.notes,
      fileName: draft.file.name,
      fileUrl: '',
      storagePath: 'local/$id/${draft.file.name}',
      mimeType: draft.file.mimeType,
      fileSize: draft.file.size,
      uploadStatus: HealthRecordUploadStatus.uploaded,
      createdAt: DateTime.now(),
    );
    onProgress(UploadStage.saving, 1);
    await _write([..._read(draft.userId), record]);
    return id;
  }

  @override
  Future<void> deleteRecord(HealthRecord record) async => _write(
    _read(record.userId).where((item) => item.id != record.id).toList(),
  );
}
