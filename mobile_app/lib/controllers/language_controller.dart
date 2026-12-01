import 'package:flutter/widgets.dart';
import '../services/language_storage.dart';

enum AppLanguage { system, zh, en, ja }

class LanguageController extends ChangeNotifier {
  final _storage = LanguageStorage();
  AppLanguage _language = AppLanguage.system;
  AppLanguage get language => _language;
  bool saving = false;
  bool _disposed = false;
  static const traditionalChinese = Locale.fromSubtags(
    languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW');
  Locale? get locale => switch (_language) {
    AppLanguage.system => null,
    AppLanguage.zh => traditionalChinese,
    AppLanguage.en => const Locale('en'),
    AppLanguage.ja => const Locale('ja'),
  };
  static Locale resolveSystem(List<Locale>? locales) {
    final code = locales == null || locales.isEmpty
        ? 'en' : locales.first.languageCode;
    return switch (code) {
      'zh' => traditionalChinese,
      'ja' => const Locale('ja'),
      _ => const Locale('en'),
    };
  }
  Future<void> load() async {
    try {
      final value = await _storage.read();
      _language = AppLanguage.values.firstWhere(
        (language) => language.name == value,
        orElse: () => AppLanguage.system);
    } catch (error) {
      debugPrint('Could not read language: $error');
      _language = AppLanguage.system;
    }
  }
  Future<bool> select(AppLanguage value) async {
    if (saving || _disposed) return false;
    if (value == _language) return true;
    saving = true;
    notifyListeners();
    try {
      await _storage.write(value.name);
      if (!_disposed) _language = value;
      return true;
    } catch (error) {
      debugPrint('Could not save language: $error');
      return false;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
