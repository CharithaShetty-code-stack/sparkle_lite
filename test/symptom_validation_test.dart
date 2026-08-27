import 'package:flutter_test/flutter_test.dart';
import 'package:sparkle_lite/features/symptom_tracker/data/models/symptom_log.dart';
import 'package:sparkle_lite/features/symptom_tracker/data/models/symptom_validation.dart';

void main() {
  test('requires period status and mood', () {
    expect(validatePeriodStatus(null), 'Select a period status.');
    expect(validateMood(null), 'Select a mood.');
  });

  test('rejects contradictory period and flow values', () {
    expect(validateFlow(PeriodStatus.noPeriod, FlowLevel.heavy), isNotNull);
    expect(validateFlow(PeriodStatus.periodOngoing, FlowLevel.none), isNotNull);
    expect(validateFlow(PeriodStatus.periodOngoing, FlowLevel.medium), isNull);
  });

  test('no period resolves flow to none', () {
    expect(
      resolveFlowForStatus(PeriodStatus.noPeriod, FlowLevel.heavy),
      FlowLevel.none,
    );
  });
}
