import '../../symptom_tracker/data/models/symptom_log.dart';
import 'wellness_models.dart';

InsightEntry createHealthInsight(List<SymptomLog> logs, {DateTime? now}) {
  final date = now ?? DateTime.now();
  final severe = logs.any((log) => log.painLevel >= 8);
  final irregular = logs.any(
    (log) => log.symptoms.contains(SymptomType.irregularBleeding),
  );
  final heavyDizzy = logs.any(
    (log) =>
        log.flowLevel == FlowLevel.heavy &&
        (log.notes?.toLowerCase().contains('dizz') ?? false),
  );
  final summary = severe
      ? 'Your recent log includes severe pain. Sparkle cannot determine the cause, but pain at this level may be useful to discuss with a healthcare professional.'
      : irregular
      ? 'Your recent logs include irregular bleeding. Tracking dates and related symptoms may help you prepare for a gynaecology conversation.'
      : logs.length > 1
      ? 'Your selected logs show a recurring pattern of symptoms across ${logs.length} check-ins.'
      : 'Your recent logs provide a useful record of how you have been feeling. Continue tracking changes that feel meaningful to you.';
  return InsightEntry(
    id: date.microsecondsSinceEpoch.toString(),
    createdAt: date,
    summary: summary,
    pattern: irregular
        ? 'Irregular bleeding appears in at least one selected log.'
        : logs.length > 1
        ? 'Some symptoms repeat across your selected logs.'
        : 'More logs may make patterns easier to notice.',
    questions: const [
      'Could these symptoms be related to timing in my cycle?',
      'What changes would be useful for me to track?',
      'When should I arrange a follow-up?',
    ],
    careGuidance: heavyDizzy || severe
        ? 'If symptoms feel severe, sudden, or concerning, consider seeking timely advice from a qualified healthcare professional or local urgent-care service.'
        : 'Consider professional advice if symptoms persist, worsen, or concern you.',
  );
}
