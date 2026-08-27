import '../models/symptom_log.dart';

abstract interface class SymptomRepository {
  Stream<List<SymptomLog>> watchLogs(String userId);
  Stream<SymptomLog?> watchLog(String userId, String logId);
  Future<String> createLog(SymptomLog log);
  Future<void> updateLog(SymptomLog log);
  Future<void> deleteLog(String userId, String logId);
}
