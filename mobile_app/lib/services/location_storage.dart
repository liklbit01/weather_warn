import 'package:shared_preferences/shared_preferences.dart';

/// 沿用舊版 key，重構後可保留原本的地點與順序。
class LocationStorage {
  static const key = 'selected_weather_locations_v1';

  Future<List<String>> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(key) ?? [];
  }

  Future<void> write(List<String> keys) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setStringList(key, keys)) {
      throw StateError('無法儲存地點');
    }
  }
}
