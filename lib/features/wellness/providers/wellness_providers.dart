import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/wellness_models.dart';

class WellnessState {
  const WellnessState({
    this.insights = const [],
    this.summaries = const [],
    this.family = const [],
    this.privacy = const PrivacyPreferences(),
    this.notifications = const NotificationPreferences(),
  });
  final List<InsightEntry> insights;
  final List<DoctorSummary> summaries;
  final List<FamilyMember> family;
  final PrivacyPreferences privacy;
  final NotificationPreferences notifications;
  WellnessState copyWith({
    List<InsightEntry>? insights,
    List<DoctorSummary>? summaries,
    List<FamilyMember>? family,
    PrivacyPreferences? privacy,
    NotificationPreferences? notifications,
  }) => WellnessState(
    insights: insights ?? this.insights,
    summaries: summaries ?? this.summaries,
    family: family ?? this.family,
    privacy: privacy ?? this.privacy,
    notifications: notifications ?? this.notifications,
  );
}

class WellnessController extends Notifier<WellnessState> {
  static const _key = 'sparkle.wellness';
  @override
  WellnessState build() {
    final raw = ref.watch(localStoreProvider).getString(_key);
    if (raw == null) return const WellnessState();
    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      return WellnessState(
        insights: (map['insights'] as List? ?? const []).map((item) {
          final m = Map<String, dynamic>.from(item as Map);
          return InsightEntry(
            id: m['id'],
            createdAt: DateTime.parse(m['createdAt']),
            summary: m['summary'],
            pattern: m['pattern'],
            questions: List<String>.from(m['questions']),
            careGuidance: m['careGuidance'],
          );
        }).toList(),
        summaries: (map['summaries'] as List? ?? const []).map((item) {
          final m = Map<String, dynamic>.from(item as Map);
          return DoctorSummary(
            id: m['id'],
            createdAt: DateTime.parse(m['createdAt']),
            content: m['content'],
          );
        }).toList(),
        family: (map['family'] as List? ?? const []).map((item) {
          final m = Map<String, dynamic>.from(item as Map);
          return FamilyMember(
            id: m['id'],
            name: m['name'],
            relationship: m['relationship'],
            ageRange: m['ageRange'],
            notes: m['notes'] ?? '',
          );
        }).toList(),
        privacy: PrivacyPreferences(
          hideSensitiveDashboardDetails: map['hide'] ?? true,
          useGenericNotificationText: map['generic'] ?? true,
          allowDetailedNotificationText: map['detailed'] ?? false,
          requireConfirmationBeforeSharing: map['confirmShare'] ?? true,
          familyProfileAccessEnabled: map['familyAccess'] ?? false,
        ),
        notifications: NotificationPreferences(
          enabled: map['reminders'] ?? true,
          genericText: map['notificationGeneric'] ?? true,
          detailedText: map['notificationDetailed'] ?? false,
          hour: map['hour'] ?? 8,
          minute: map['minute'] ?? 0,
        ),
      );
    } catch (_) {
      return const WellnessState();
    }
  }

  Future<void> _save() => ref
      .read(localStoreProvider)
      .setString(
        _key,
        jsonEncode({
          'insights': state.insights
              .map(
                (e) => {
                  'id': e.id,
                  'createdAt': e.createdAt.toIso8601String(),
                  'summary': e.summary,
                  'pattern': e.pattern,
                  'questions': e.questions,
                  'careGuidance': e.careGuidance,
                },
              )
              .toList(),
          'summaries': state.summaries
              .map(
                (e) => {
                  'id': e.id,
                  'createdAt': e.createdAt.toIso8601String(),
                  'content': e.content,
                },
              )
              .toList(),
          'family': state.family
              .map(
                (e) => {
                  'id': e.id,
                  'name': e.name,
                  'relationship': e.relationship,
                  'ageRange': e.ageRange,
                  'notes': e.notes,
                },
              )
              .toList(),
          'hide': state.privacy.hideSensitiveDashboardDetails,
          'generic': state.privacy.useGenericNotificationText,
          'detailed': state.privacy.allowDetailedNotificationText,
          'confirmShare': state.privacy.requireConfirmationBeforeSharing,
          'familyAccess': state.privacy.familyProfileAccessEnabled,
          'reminders': state.notifications.enabled,
          'notificationGeneric': state.notifications.genericText,
          'notificationDetailed': state.notifications.detailedText,
          'hour': state.notifications.hour,
          'minute': state.notifications.minute,
        }),
      );
  Future<void> saveInsight(InsightEntry item) async {
    state = state.copyWith(insights: [item, ...state.insights]);
    await _save();
  }

  Future<void> saveSummary(String content) async {
    final now = DateTime.now();
    state = state.copyWith(
      summaries: [
        DoctorSummary(
          id: now.microsecondsSinceEpoch.toString(),
          createdAt: now,
          content: content,
        ),
        ...state.summaries,
      ],
    );
    await _save();
  }

  Future<void> savePrivacy(PrivacyPreferences value) async {
    state = state.copyWith(privacy: value);
    await _save();
  }

  Future<void> saveNotifications(NotificationPreferences value) async {
    state = state.copyWith(notifications: value);
    await _save();
  }

  Future<void> saveFamily(FamilyMember value) async {
    final id = value.id.isEmpty ? const Uuid().v4() : value.id;
    final item = FamilyMember(
      id: id,
      name: value.name,
      relationship: value.relationship,
      ageRange: value.ageRange,
      notes: value.notes,
    );
    state = state.copyWith(
      family: [item, ...state.family.where((e) => e.id != id)],
    );
    await _save();
  }

  Future<void> deleteFamily(String id) async {
    state = state.copyWith(
      family: state.family.where((e) => e.id != id).toList(),
    );
    await _save();
  }
}

final wellnessProvider = NotifierProvider<WellnessController, WellnessState>(
  WellnessController.new,
);
