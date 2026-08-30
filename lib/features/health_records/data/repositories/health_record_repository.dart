import '../models/health_file.dart';
import '../models/health_record.dart';

enum UploadStage { preparing, uploading, saving }

class HealthRecordDraft {
  const HealthRecordDraft({
    required this.userId,
    required this.title,
    required this.recordType,
    required this.recordDate,
    required this.file,
    this.doctorOrClinicName,
    this.notes,
  });

  final String userId;
  final String title;
  final HealthRecordType recordType;
  final DateTime recordDate;
  final String? doctorOrClinicName;
  final String? notes;
  final SelectedHealthFile file;
}

abstract interface class HealthRecordRepository {
  Stream<List<HealthRecord>> watchRecords(String userId);
  Stream<HealthRecord?> watchRecord(String userId, String recordId);
  Future<String> uploadRecord(
    HealthRecordDraft draft, {
    required void Function(UploadStage stage, double? progress) onProgress,
  });
  Future<void> deleteRecord(HealthRecord record);
}
