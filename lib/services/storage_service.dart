import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  late final SharedPreferencesAsync _prefs;

  Future<void> initialize() async {
    _prefs = SharedPreferencesAsync();
  }

  void setKey(String key, String value) async {
    await _prefs.setString(key, value);
  }

  Future<void> setKeyAsInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  Future<int?> getKeyAsInt(String key) async {
    return await _prefs.getInt(key);
  }

  Future<String?> getKey(String key) async {
    return await _prefs.getString(key);
  }
}
