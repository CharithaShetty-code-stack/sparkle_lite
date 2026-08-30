import 'package:intl/intl.dart';

import '../../health_records/data/models/health_record.dart';
import '../../profile/data/health_profile.dart';
import '../../symptom_tracker/data/models/symptom_log.dart';

String generateDoctorSummary({
  required HealthProfile profile,
  required List<SymptomLog> logs,
  required List<HealthRecord> records,
  required List<String> questions,
  String notes = '',
  DateTime? generatedAt,
}) {
  final date = generatedAt ?? DateTime.now();
  String safe(String? value) =>
      value == null || value.trim().isEmpty ? 'None listed' : value.trim();
  return '''Doctor Visit Summary

Generated: ${DateFormat.yMMMMd().format(date)}

Profile
Preferred name: ${profile.nickname}
Age range: ${profile.ageRange.label}
Life stage: ${profile.lifeStage.label}

Recent symptoms
${logs.isEmpty ? 'No recent symptom logs selected.' : logs.map((log) => '${DateFormat.yMMMd().format(log.date)} — Pain ${log.painLevel}/10; ${log.symptoms.isEmpty ? 'no symptoms selected' : log.symptoms.map((item) => item.label).join(', ')}').join('\n')}

Period history
${logs.isEmpty ? 'No recent period entries.' : logs.map((log) => '${DateFormat.yMMMd().format(log.date)} — ${log.periodStatus.label}, ${log.flowLevel.label.toLowerCase()} flow').join('\n')}

Health records
${records.isEmpty ? 'No health records selected.' : records.map((record) => '${record.title} — ${record.recordType.label}, ${DateFormat.yMMMd().format(record.recordDate)}').join('\n')}

Current medications
${safe(profile.currentMedications)}

Questions I'd like to ask
${questions.isEmpty ? 'None listed' : questions.map((item) => '• $item').join('\n')}

Personal notes
${safe(notes)}''';
}
