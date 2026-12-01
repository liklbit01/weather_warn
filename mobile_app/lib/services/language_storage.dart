import 'package:shared_preferences/shared_preferences.dart';

class LanguageStorage {
  static const key = 'app_language_v1';
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(key);
  Future<void> write(String value) async {
    final preferences = await SharedPreferences.getInstance();
    final success = value == 'system'
        ? await preferences.remove(key)
        : await preferences.setString(key, value);
    if (!success) throw StateError('Could not save language');
  }
}
