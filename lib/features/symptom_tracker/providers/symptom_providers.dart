import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/models/symptom_log.dart';
import '../data/repositories/firestore_symptom_repository.dart';
import '../data/repositories/symptom_repository.dart';

final symptomRepositoryProvider = Provider<SymptomRepository>((ref) {
  return FirestoreSymptomRepository(FirebaseFirestore.instance);
});

final symptomLogsProvider = StreamProvider<List<SymptomLog>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(const []);
  return ref.watch(symptomRepositoryProvider).watchLogs(user.uid);
});

final latestSymptomLogProvider = Provider<AsyncValue<SymptomLog?>>((ref) {
  return ref
      .watch(symptomLogsProvider)
      .whenData((logs) => logs.isEmpty ? null : logs.first);
});

final symptomLogProvider = StreamProvider.family<SymptomLog?, String>((
  ref,
  id,
) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(symptomRepositoryProvider).watchLog(user.uid, id);
});
