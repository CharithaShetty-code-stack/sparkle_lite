import 'package:cloud_firestore/cloud_firestore.dart';

enum HealthRecordType {
  labReport,
  prescription,
  scanReport,
  doctorVisitNote,
  vaccinationRecord,
  other,
}

enum HealthRecordUploadStatus { uploaded }

extension HealthRecordTypeLabel on HealthRecordType {
  String get label => const {
    HealthRecordType.labReport: 'Lab report',
    HealthRecordType.prescription: 'Prescription',
    HealthRecordType.scanReport: 'Scan report',
    HealthRecordType.doctorVisitNote: 'Doctor visit note',
    HealthRecordType.vaccinationRecord: 'Vaccination record',
    HealthRecordType.other: 'Other',
  }[this]!;
}

class HealthRecord {
  const HealthRecord({
    required this.id,
    required this.userId,
    required this.title,
    required this.recordType,
    required this.recordDate,
    required this.fileName,
    required this.fileUrl,
    required this.storagePath,
    required this.mimeType,
    required this.fileSize,
    required this.uploadStatus,
    this.doctorOrClinicName,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final String title;
  final HealthRecordType recordType;
  final DateTime recordDate;
  final String? doctorOrClinicName;
  final String? notes;
  final String fileName;
  final String fileUrl;
  final String storagePath;
  final String mimeType;
  final int fileSize;
  final HealthRecordUploadStatus uploadStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasOpenableFileUrl {
    final uri = Uri.tryParse(fileUrl.trim());
    return uri != null &&
        uri.hasAuthority &&
        (uri.scheme == 'https' || uri.scheme == 'http');
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'userId': userId,
    'title': title,
    'recordType': recordType.name,
    'recordDate': Timestamp.fromDate(
      DateTime(recordDate.year, recordDate.month, recordDate.day),
    ),
    'doctorOrClinicName': doctorOrClinicName,
    'notes': notes,
    'fileName': fileName,
    'fileUrl': fileUrl,
    'storagePath': storagePath,
    'mimeType': mimeType,
    'fileSize': fileSize,
    'uploadStatus': uploadStatus.name,
  };

  factory HealthRecord.fromMap(String id, Map<String, dynamic> map) {
    T enumValue<T extends Enum>(List<T> values, Object? name, T fallback) {
      return values.where((value) => value.name == name).firstOrNull ??
          fallback;
    }

    return HealthRecord(
      id: id,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      recordType: enumValue(
        HealthRecordType.values,
        map['recordType'],
        HealthRecordType.other,
      ),
      recordDate: (map['recordDate'] as Timestamp).toDate(),
      doctorOrClinicName: map['doctorOrClinicName'] as String?,
      notes: map['notes'] as String?,
      fileName: map['fileName'] as String? ?? '',
      fileUrl: map['fileUrl'] as String? ?? '',
      storagePath: map['storagePath'] as String? ?? '',
      mimeType: map['mimeType'] as String? ?? 'application/octet-stream',
      fileSize: (map['fileSize'] as num?)?.round() ?? 0,
      uploadStatus: enumValue(
        HealthRecordUploadStatus.values,
        map['uploadStatus'],
        HealthRecordUploadStatus.uploaded,
      ),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
