import 'package:flutter_test/flutter_test.dart';
import 'package:sparkle_lite/features/health_records/data/models/health_record.dart';

void main() {
  test('serializes and deserializes stable health record values', () {
    final original = HealthRecord(
      id: 'record-1',
      userId: 'user-1',
      title: 'Blood test',
      recordType: HealthRecordType.labReport,
      recordDate: DateTime(2026, 8, 24),
      doctorOrClinicName: 'Clinic',
      notes: 'Private note',
      fileName: 'report.pdf',
      fileUrl: 'https://example.invalid/report',
      storagePath: 'healthRecords/user-1/record-1/report.pdf',
      mimeType: 'application/pdf',
      fileSize: 1024,
      uploadStatus: HealthRecordUploadStatus.uploaded,
    );

    final map = original.toMap();
    final restored = HealthRecord.fromMap(original.id, map);

    expect(map['recordType'], 'labReport');
    expect(map['uploadStatus'], 'uploaded');
    expect(restored.id, original.id);
    expect(restored.userId, original.userId);
    expect(restored.title, original.title);
    expect(restored.recordType, original.recordType);
    expect(restored.recordDate.day, 24);
    expect(restored.fileName, original.fileName);
    expect(restored.storagePath, original.storagePath);
    expect(restored.fileSize, original.fileSize);
  });

  test('only web download URLs are treated as openable files', () {
    HealthRecord recordWithUrl(String url) => HealthRecord(
      id: 'record-1',
      userId: 'user-1',
      title: 'Report',
      recordType: HealthRecordType.labReport,
      recordDate: DateTime(2026, 8, 24),
      fileName: 'report.pdf',
      fileUrl: url,
      storagePath: 'local/report.pdf',
      mimeType: 'application/pdf',
      fileSize: 1024,
      uploadStatus: HealthRecordUploadStatus.uploaded,
    );

    expect(recordWithUrl('').hasOpenableFileUrl, isFalse);
    expect(recordWithUrl('local/report.pdf').hasOpenableFileUrl, isFalse);
    expect(
      recordWithUrl('https://example.com/report.pdf').hasOpenableFileUrl,
      isTrue,
    );
  });
}
