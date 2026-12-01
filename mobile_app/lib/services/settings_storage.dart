import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsStorage {
  static const key = 'app_preferences_v1';

  Future<Map<String, dynamic>> read() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(key);
    return value == null ? {} : jsonDecode(value) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, String> values) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(key, jsonEncode(values))) {
      throw StateError('Could not save settings');
    }
  }
}
