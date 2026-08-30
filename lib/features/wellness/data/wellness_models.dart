enum TimelineEventType {
  symptom,
  period,
  healthRecord,
  aiInsight,
  doctorSummary,
}

class InsightEntry {
  const InsightEntry({
    required this.id,
    required this.createdAt,
    required this.summary,
    required this.pattern,
    required this.questions,
    required this.careGuidance,
  });
  final String id;
  final DateTime createdAt;
  final String summary;
  final String pattern;
  final List<String> questions;
  final String careGuidance;
  static const disclaimer =
      'This is not a diagnosis and does not replace professional medical advice.';
}

class DoctorSummary {
  const DoctorSummary({
    required this.id,
    required this.createdAt,
    required this.content,
  });
  final String id;
  final DateTime createdAt;
  final String content;
}

class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.relationship,
    required this.ageRange,
    this.notes = '',
  });
  final String id;
  final String name;
  final String relationship;
  final String ageRange;
  final String notes;
}

class PrivacyPreferences {
  const PrivacyPreferences({
    this.hideSensitiveDashboardDetails = true,
    this.useGenericNotificationText = true,
    this.allowDetailedNotificationText = false,
    this.requireConfirmationBeforeSharing = true,
    this.familyProfileAccessEnabled = false,
  });
  final bool hideSensitiveDashboardDetails;
  final bool useGenericNotificationText;
  final bool allowDetailedNotificationText;
  final bool requireConfirmationBeforeSharing;
  final bool familyProfileAccessEnabled;
  PrivacyPreferences copyWith({
    bool? hideSensitiveDashboardDetails,
    bool? useGenericNotificationText,
    bool? allowDetailedNotificationText,
    bool? requireConfirmationBeforeSharing,
    bool? familyProfileAccessEnabled,
  }) => PrivacyPreferences(
    hideSensitiveDashboardDetails:
        hideSensitiveDashboardDetails ?? this.hideSensitiveDashboardDetails,
    useGenericNotificationText:
        useGenericNotificationText ?? this.useGenericNotificationText,
    allowDetailedNotificationText:
        allowDetailedNotificationText ?? this.allowDetailedNotificationText,
    requireConfirmationBeforeSharing:
        requireConfirmationBeforeSharing ??
        this.requireConfirmationBeforeSharing,
    familyProfileAccessEnabled:
        familyProfileAccessEnabled ?? this.familyProfileAccessEnabled,
  );
}

class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = true,
    this.genericText = true,
    this.detailedText = false,
    this.hour = 8,
    this.minute = 0,
  });
  final bool enabled;
  final bool genericText;
  final bool detailedText;
  final int hour;
  final int minute;
  NotificationPreferences copyWith({
    bool? enabled,
    bool? genericText,
    bool? detailedText,
    int? hour,
    int? minute,
  }) => NotificationPreferences(
    enabled: enabled ?? this.enabled,
    genericText: genericText ?? this.genericText,
    detailedText: detailedText ?? this.detailedText,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
  );
}

class TimelineEvent {
  const TimelineEvent({
    required this.id,
    required this.date,
    required this.type,
    required this.title,
    required this.summary,
  });
  final String id;
  final DateTime date;
  final TimelineEventType type;
  final String title;
  final String summary;
}
