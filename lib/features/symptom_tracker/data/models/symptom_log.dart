import 'package:cloud_firestore/cloud_firestore.dart';

enum PeriodStatus { noPeriod, periodStarted, periodOngoing, periodEnded }

enum FlowLevel { none, light, medium, heavy }

enum Mood { calm, anxious, tired, irritable, happy, sad }

enum SymptomType {
  cramps,
  headache,
  bloating,
  fatigue,
  nausea,
  spotting,
  irregularBleeding,
  other,
}

extension PeriodStatusLabel on PeriodStatus {
  String get label => const {
    PeriodStatus.noPeriod: 'No period',
    PeriodStatus.periodStarted: 'Period started',
    PeriodStatus.periodOngoing: 'Period ongoing',
    PeriodStatus.periodEnded: 'Period ended',
  }[this]!;
}

extension FlowLevelLabel on FlowLevel {
  String get label => const {
    FlowLevel.none: 'None',
    FlowLevel.light: 'Light',
    FlowLevel.medium: 'Medium',
    FlowLevel.heavy: 'Heavy',
  }[this]!;
}

extension MoodLabel on Mood {
  String get label => name[0].toUpperCase() + name.substring(1);
}

extension SymptomTypeLabel on SymptomType {
  String get label => const {
    SymptomType.cramps: 'Cramps',
    SymptomType.headache: 'Headache',
    SymptomType.bloating: 'Bloating',
    SymptomType.fatigue: 'Fatigue',
    SymptomType.nausea: 'Nausea',
    SymptomType.spotting: 'Spotting',
    SymptomType.irregularBleeding: 'Irregular bleeding',
    SymptomType.other: 'Other',
  }[this]!;
}

class SymptomLog {
  const SymptomLog({
    required this.id,
    required this.userId,
    required this.date,
    required this.periodStatus,
    required this.flowLevel,
    required this.painLevel,
    required this.mood,
    required this.symptoms,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final DateTime date;
  final PeriodStatus periodStatus;
  final FlowLevel flowLevel;
  final int painLevel;
  final Mood mood;
  final List<SymptomType> symptoms;
  final String? notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'userId': userId,
    'date': Timestamp.fromDate(DateTime(date.year, date.month, date.day)),
    'periodStatus': periodStatus.name,
    'flowLevel': flowLevel.name,
    'painLevel': painLevel,
    'mood': mood.name,
    'symptoms': symptoms.map((symptom) => symptom.name).toList(),
    'notes': notes,
  };

  factory SymptomLog.fromMap(String id, Map<String, dynamic> map) {
    T parseEnum<T extends Enum>(List<T> values, Object? raw, T fallback) {
      return values.where((value) => value.name == raw).firstOrNull ?? fallback;
    }

    return SymptomLog(
      id: id,
      userId: map['userId'] as String? ?? '',
      date: (map['date'] as Timestamp).toDate(),
      periodStatus: parseEnum(
        PeriodStatus.values,
        map['periodStatus'],
        PeriodStatus.noPeriod,
      ),
      flowLevel: parseEnum(FlowLevel.values, map['flowLevel'], FlowLevel.none),
      painLevel: (map['painLevel'] as num?)?.round() ?? 0,
      mood: parseEnum(Mood.values, map['mood'], Mood.calm),
      symptoms: (map['symptoms'] as List? ?? const [])
          .map(
            (value) => SymptomType.values
                .where((symptom) => symptom.name == value)
                .firstOrNull,
          )
          .whereType<SymptomType>()
          .toList(),
      notes: map['notes'] as String?,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}
