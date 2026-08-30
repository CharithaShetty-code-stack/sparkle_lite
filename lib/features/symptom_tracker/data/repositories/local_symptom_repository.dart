import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../../core/data/local_store.dart';
import '../models/symptom_log.dart';
import 'symptom_repository.dart';

class LocalSymptomRepository implements SymptomRepository {
  LocalSymptomRepository(this._store);
  static const _key = 'sparkle.symptoms';
  final LocalStore _store;
  final _changes = StreamController<void>.broadcast();

  List<SymptomLog> _read(String userId) => _store.readList(_key).map((map) {
    T parse<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((item) => item.name == name).firstOrNull ?? fallback;
    return SymptomLog(
      id: map['id'] as String,
      userId: userId,
      date: DateTime.parse(map['date'] as String),
      periodStatus: parse(
        PeriodStatus.values,
        map['periodStatus'] as String?,
        PeriodStatus.noPeriod,
      ),
      flowLevel: parse(
        FlowLevel.values,
        map['flowLevel'] as String?,
        FlowLevel.none,
      ),
      painLevel: map['painLevel'] as int? ?? 0,
      mood: parse(Mood.values, map['mood'] as String?, Mood.calm),
      symptoms: (map['symptoms'] as List? ?? const [])
          .map(
            (name) => SymptomType.values
                .where((item) => item.name == name)
                .firstOrNull,
          )
          .whereType<SymptomType>()
          .toList(),
      notes: map['notes'] as String?,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? ''),
    );
  }).toList()..sort((a, b) => b.date.compareTo(a.date));

  Map<String, dynamic> _map(SymptomLog log) => {
    'id': log.id,
    'date': log.date.toIso8601String(),
    'periodStatus': log.periodStatus.name,
    'flowLevel': log.flowLevel.name,
    'painLevel': log.painLevel,
    'mood': log.mood.name,
    'symptoms': log.symptoms.map((item) => item.name).toList(),
    'notes': log.notes,
    'createdAt': (log.createdAt ?? DateTime.now()).toIso8601String(),
  };

  Future<void> _write(List<SymptomLog> logs) async {
    await _store.writeList(_key, logs.map(_map).toList());
    _changes.add(null);
  }

  @override
  Stream<List<SymptomLog>> watchLogs(String userId) async* {
    yield _read(userId);
    await for (final _ in _changes.stream) {
      yield _read(userId);
    }
  }

  @override
  Stream<SymptomLog?> watchLog(String userId, String logId) => watchLogs(
    userId,
  ).map((logs) => logs.where((log) => log.id == logId).firstOrNull);
  @override
  Future<String> createLog(SymptomLog log) async {
    final id = const Uuid().v4();
    await _write([
      ..._read(log.userId),
      SymptomLog(
        id: id,
        userId: log.userId,
        date: log.date,
        periodStatus: log.periodStatus,
        flowLevel: log.flowLevel,
        painLevel: log.painLevel,
        mood: log.mood,
        symptoms: log.symptoms,
        notes: log.notes,
        createdAt: DateTime.now(),
      ),
    ]);
    return id;
  }

  @override
  Future<void> updateLog(SymptomLog log) async => _write(
    _read(log.userId).map((item) => item.id == log.id ? log : item).toList(),
  );
  @override
  Future<void> deleteLog(String userId, String logId) async =>
      _write(_read(userId).where((item) => item.id != logId).toList());
}
