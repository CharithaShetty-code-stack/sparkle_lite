import 'package:flutter_test/flutter_test.dart';
import 'package:sparkle_lite/features/symptom_tracker/data/models/symptom_log.dart';

void main() {
  test('serializes and deserializes stable symptom values', () {
    final original = SymptomLog(
      id: 'log-1',
      userId: 'user-1',
      date: DateTime(2026, 5, 20),
      periodStatus: PeriodStatus.periodOngoing,
      flowLevel: FlowLevel.medium,
      painLevel: 6,
      mood: Mood.tired,
      symptoms: const [SymptomType.cramps, SymptomType.bloating],
      notes: 'Optional note',
    );

    final map = original.toMap();
    final restored = SymptomLog.fromMap(original.id, map);

    expect(map['periodStatus'], 'periodOngoing');
    expect(map['symptoms'], ['cramps', 'bloating']);
    expect(restored.id, original.id);
    expect(restored.userId, original.userId);
    expect(restored.date.year, 2026);
    expect(restored.date.month, 5);
    expect(restored.date.day, 20);
    expect(restored.periodStatus, PeriodStatus.periodOngoing);
    expect(restored.flowLevel, FlowLevel.medium);
    expect(restored.painLevel, 6);
    expect(restored.mood, Mood.tired);
    expect(restored.symptoms, original.symptoms);
    expect(restored.notes, original.notes);
  });
}
