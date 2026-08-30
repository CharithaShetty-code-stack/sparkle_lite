import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/models/health_record.dart';
import '../data/repositories/local_health_record_repository.dart';
import '../data/repositories/health_record_repository.dart';

final healthRecordRepositoryProvider = Provider<HealthRecordRepository>((ref) {
  return LocalHealthRecordRepository(ref.watch(localStoreProvider));
});

final healthRecordsProvider = StreamProvider<List<HealthRecord>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(healthRecordRepositoryProvider).watchRecords(user.uid);
});

final latestHealthRecordProvider = Provider<AsyncValue<HealthRecord?>>((ref) {
  return ref
      .watch(healthRecordsProvider)
      .whenData((records) => records.isEmpty ? null : records.first);
});

final healthRecordProvider = StreamProvider.family<HealthRecord?, String>((
  ref,
  id,
) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(healthRecordRepositoryProvider).watchRecord(user.uid, id);
});
