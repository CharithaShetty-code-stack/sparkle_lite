import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStore {
  LocalStore(this.preferences);
  final SharedPreferences preferences;

  String? getString(String key) => preferences.getString(key);
  Future<void> setString(String key, String value) =>
      preferences.setString(key, value);
  Future<void> remove(String key) => preferences.remove(key);
  Future<void> clearSparkleData() async {
    for (final key in preferences.getKeys().where(
      (key) => key.startsWith('sparkle.'),
    )) {
      await preferences.remove(key);
    }
  }

  List<Map<String, dynamic>> readList(String key) {
    final raw = getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) =>
      setString(key, jsonEncode(value));
}

class StoreSignal {
  final _controller = StreamController<void>.broadcast();
  Stream<void> get stream => _controller.stream;
  void notify() => _controller.add(null);
}
