import 'package:flutter_test/flutter_test.dart';
import 'package:sparkle_lite/features/health_records/data/models/health_record.dart';
import 'package:sparkle_lite/features/profile/data/health_profile.dart';
import 'package:sparkle_lite/features/symptom_tracker/data/models/symptom_log.dart';
import 'package:sparkle_lite/features/wellness/data/doctor_summary_generator.dart';
import 'package:sparkle_lite/features/wellness/data/mock_health_engine.dart';
import 'package:sparkle_lite/features/wellness/data/wellness_models.dart';

void main() {
  test('severe pain insight remains non-diagnostic', () {
    final insight = createHealthInsight([
      SymptomLog(id: '1', userId: 'u', date: DateTime(2026, 8, 30), periodStatus: PeriodStatus.periodOngoing, flowLevel: FlowLevel.medium, painLevel: 9, mood: Mood.tired, symptoms: const [SymptomType.cramps]),
    ], now: DateTime(2026, 8, 30));
    expect(insight.summary, contains('cannot determine the cause'));
    expect(InsightEntry.disclaimer, contains('not a diagnosis'));
  });

  test('doctor summary includes profile sections and questions', () {
    const profile = HealthProfile(uid: 'u', nickname: 'Maya', ageRange: AgeRange.age25To34, lifeStage: LifeStage.periodTracking, knownConditions: [], hideSensitiveDashboardDetails: true, useGenericNotificationText: true, profileCompleted: true);
    final value = generateDoctorSummary(profile: profile, logs: const [], records: const <HealthRecord>[], questions: const ['What should I track?'], generatedAt: DateTime(2026, 8, 30));
    expect(value, contains('Doctor Visit Summary'));
    expect(value, contains('Preferred name: Maya'));
    expect(value, contains('What should I track?'));
  });

  test('privacy defaults are conservative', () {
    const value = PrivacyPreferences();
    expect(value.hideSensitiveDashboardDetails, isTrue);
    expect(value.useGenericNotificationText, isTrue);
    expect(value.allowDetailedNotificationText, isFalse);
    expect(value.requireConfirmationBeforeSharing, isTrue);
  });
}
