import 'package:hive_ce_flutter/adapters.dart';

class StorageService {
  // Singleton
  static StorageService? _instance;

  // Private Constructor
  StorageService._();

  // Factory Constructor
  factory StorageService() {
    _instance ??= StorageService._();
    return _instance!;
  }

  // Constants
  static const String _PreferencesBox = "PreferencesBox";

  // Data
  late final Box _prefs;

  Future<void> initialize() async {
    await Hive.initFlutter();
    await Hive.openBox(_PreferencesBox);
    _prefs = Hive.box(_PreferencesBox);
  }

  Future<void> deinitialize() async {
    await _prefs.close();
  }

  Future<void> setKey(String key, String value) async {
    await _prefs.put(key, value);
  }

  Future<void> removeKey(String key) async {
    await _prefs.delete(key);
  }

  int? getKeyAsInt(String key) {
    String? value = _prefs.get(key) as String?;
    if (value != null) {
      return int.tryParse(value);
    }

    return null;
  }

  String? getKey(String key) {
    return _prefs.get(key) as String?;
  }
}
