import 'package:cloud_firestore/cloud_firestore.dart';

enum AgeRange { under18, age18To24, age25To34, age35To44, age45To54, age55Plus }

enum LifeStage {
  generalWellness,
  periodTracking,
  fertilityPlanning,
  pregnancy,
  postpartum,
  menopause,
}

enum MenstrualCycleStatus {
  regular,
  irregular,
  notTracking,
  notApplicable,
  preferNotToSay,
}

extension AgeRangeLabel on AgeRange {
  String get label => const {
    AgeRange.under18: 'Under 18',
    AgeRange.age18To24: '18–24',
    AgeRange.age25To34: '25–34',
    AgeRange.age35To44: '35–44',
    AgeRange.age45To54: '45–54',
    AgeRange.age55Plus: '55+',
  }[this]!;
}

extension LifeStageLabel on LifeStage {
  String get label => const {
    LifeStage.generalWellness: 'General wellness',
    LifeStage.periodTracking: 'Period tracking',
    LifeStage.fertilityPlanning: 'Fertility planning',
    LifeStage.pregnancy: 'Pregnancy',
    LifeStage.postpartum: 'Postpartum',
    LifeStage.menopause: 'Menopause / perimenopause',
  }[this]!;
}

extension CycleStatusLabel on MenstrualCycleStatus {
  String get label => const {
    MenstrualCycleStatus.regular: 'Regular',
    MenstrualCycleStatus.irregular: 'Irregular',
    MenstrualCycleStatus.notTracking: 'Not currently tracking',
    MenstrualCycleStatus.notApplicable: 'Not applicable',
    MenstrualCycleStatus.preferNotToSay: 'Prefer not to say',
  }[this]!;
}

class HealthProfile {
  const HealthProfile({
    required this.uid,
    required this.nickname,
    required this.ageRange,
    required this.lifeStage,
    required this.knownConditions,
    required this.hideSensitiveDashboardDetails,
    required this.useGenericNotificationText,
    required this.profileCompleted,
    this.menstrualCycleStatus,
    this.currentMedications,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String nickname;
  final AgeRange ageRange;
  final LifeStage lifeStage;
  final MenstrualCycleStatus? menstrualCycleStatus;
  final List<String> knownConditions;
  final String? currentMedications;
  final bool hideSensitiveDashboardDetails;
  final bool useGenericNotificationText;
  final bool profileCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory HealthProfile.fromMap(String uid, Map<String, dynamic> map) {
    T enumValue<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((value) => value.name == name).firstOrNull ?? fallback;
    final cycleName = map['menstrualCycleStatus'] as String?;
    return HealthProfile(
      uid: uid,
      nickname: map['nickname'] as String? ?? '',
      ageRange: enumValue(
        AgeRange.values,
        map['ageRange'] as String?,
        AgeRange.age25To34,
      ),
      lifeStage: enumValue(
        LifeStage.values,
        map['lifeStage'] as String?,
        LifeStage.generalWellness,
      ),
      menstrualCycleStatus: cycleName == null
          ? null
          : enumValue(
              MenstrualCycleStatus.values,
              cycleName,
              MenstrualCycleStatus.preferNotToSay,
            ),
      knownConditions: List<String>.from(
        map['knownConditions'] as List? ?? const [],
      ),
      currentMedications: map['currentMedications'] as String?,
      hideSensitiveDashboardDetails: map['privacyPreference'] as bool? ?? true,
      useGenericNotificationText:
          map['notificationPreference'] as bool? ?? true,
      profileCompleted: map['profileCompleted'] as bool? ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, Object?> toMap() => {
    'uid': uid,
    'nickname': nickname,
    'ageRange': ageRange.name,
    'lifeStage': lifeStage.name,
    'menstrualCycleStatus': menstrualCycleStatus?.name,
    'knownConditions': knownConditions,
    'currentMedications': currentMedications,
    'privacyPreference': hideSensitiveDashboardDetails,
    'notificationPreference': useGenericNotificationText,
    'profileCompleted': profileCompleted,
  };
}
