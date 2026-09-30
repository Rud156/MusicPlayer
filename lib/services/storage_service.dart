import 'package:hive_ce_flutter/adapters.dart';

class StorageService {
  static const String _PreferencesBox = "PreferencesBox";

  late final Box _prefs;

  Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(_PreferencesBox);
    _prefs = Hive.box(_PreferencesBox);
  }

  Future<void> setKey(String key, String value) async {
    await _prefs.put(key, value);
  }

  int? getKeyAsInt(String key) {
    return _prefs.get(key) as int?;
  }

  String? getKey(String key) {
    return _prefs.get(key) as String?;
  }
}
