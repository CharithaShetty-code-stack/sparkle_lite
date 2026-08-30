import 'dart:async';
import 'dart:convert';

import '../../../core/data/local_store.dart';
import 'health_profile.dart';
import 'profile_repository.dart';

class LocalProfileRepository implements ProfileRepository {
  LocalProfileRepository(this._store);
  static const _key = 'sparkle.profile';
  final LocalStore _store;
  final _changes = StreamController<void>.broadcast();

  HealthProfile? _read(String uid) {
    final raw = _store.getString(_key);
    if (raw == null) return null;
    final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
    T parse<T extends Enum>(List<T> values, String? name, T fallback) =>
        values.where((item) => item.name == name).firstOrNull ?? fallback;
    return HealthProfile(
      uid: uid,
      nickname: map['nickname'] as String? ?? '',
      ageRange: parse(
        AgeRange.values,
        map['ageRange'] as String?,
        AgeRange.age25To34,
      ),
      lifeStage: parse(
        LifeStage.values,
        map['lifeStage'] as String?,
        LifeStage.generalWellness,
      ),
      menstrualCycleStatus: map['menstrualCycleStatus'] == null
          ? null
          : parse(
              MenstrualCycleStatus.values,
              map['menstrualCycleStatus'] as String?,
              MenstrualCycleStatus.preferNotToSay,
            ),
      knownConditions: List<String>.from(
        map['knownConditions'] as List? ?? const [],
      ),
      currentMedications: map['currentMedications'] as String?,
      hideSensitiveDashboardDetails:
          map['hideSensitiveDashboardDetails'] as bool? ?? true,
      useGenericNotificationText:
          map['useGenericNotificationText'] as bool? ?? true,
      profileCompleted: map['profileCompleted'] as bool? ?? false,
    );
  }

  @override
  Stream<HealthProfile?> watchProfile(String uid) async* {
    yield _read(uid);
    await for (final _ in _changes.stream) {
      yield _read(uid);
    }
  }

  @override
  Future<void> saveCompletedProfile(HealthProfile profile) async {
    await _store.setString(
      _key,
      jsonEncode({
        'nickname': profile.nickname,
        'ageRange': profile.ageRange.name,
        'lifeStage': profile.lifeStage.name,
        'menstrualCycleStatus': profile.menstrualCycleStatus?.name,
        'knownConditions': profile.knownConditions,
        'currentMedications': profile.currentMedications,
        'hideSensitiveDashboardDetails': profile.hideSensitiveDashboardDetails,
        'useGenericNotificationText': profile.useGenericNotificationText,
        'profileCompleted': profile.profileCompleted,
      }),
    );
    _changes.add(null);
  }
}
