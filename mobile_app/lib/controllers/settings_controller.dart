import 'package:flutter/material.dart';
import '../services/settings_storage.dart';

enum TemperatureUnit { celsius, fahrenheit }

/// Appearance and temperature preferences shared by the app's pages.
class SettingsController extends ChangeNotifier {
  SettingsController({SettingsStorage? storage})
      : _storage = storage ?? SettingsStorage();

  final SettingsStorage _storage;
  ThemeMode _themeMode = ThemeMode.system;
  TemperatureUnit _temperatureUnit = TemperatureUnit.celsius;
  ThemeMode get themeMode => _themeMode;
  TemperatureUnit get temperatureUnit => _temperatureUnit;
  bool saving = false;
  bool _disposed = false;

  Future<void> load() async {
    try {
      final values = await _storage.read();
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == values['themeMode'],
        orElse: () => ThemeMode.system);
      _temperatureUnit = TemperatureUnit.values.firstWhere(
        (unit) => unit.name == values['temperatureUnit'],
        orElse: () => TemperatureUnit.celsius);
    } catch (error) {
      debugPrint('Could not read settings: $error');
    }
  }

  Future<bool> setThemeMode(ThemeMode value) => _save(themeMode: value);
  Future<bool> setTemperatureUnit(TemperatureUnit value) =>
      _save(temperatureUnit: value);

  Future<bool> _save({ThemeMode? themeMode, TemperatureUnit? temperatureUnit}) async {
    if (saving || _disposed) return false;
    final nextTheme = themeMode ?? _themeMode;
    final nextTemperature = temperatureUnit ?? _temperatureUnit;
    if (nextTheme == _themeMode && nextTemperature == _temperatureUnit) return true;
    saving = true;
    notifyListeners();
    try {
      await _storage.write({
        'themeMode': nextTheme.name,
        'temperatureUnit': nextTemperature.name,
      });
      if (!_disposed) {
        _themeMode = nextTheme;
        _temperatureUnit = nextTemperature;
      }
      return true;
    } catch (error) {
      debugPrint('Could not save settings: $error');
      return false;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Weather sources should retain Celsius; convert only when displaying.
  double displayTemperature(double celsius) =>
      _temperatureUnit == TemperatureUnit.celsius ? celsius : celsius * 9 / 5 + 32;

  String get temperatureSymbol =>
      _temperatureUnit == TemperatureUnit.celsius ? '°C' : '°F';

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
