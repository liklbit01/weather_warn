import 'package:flutter/material.dart';
import 'app.dart';
import 'controllers/language_controller.dart';
import 'controllers/settings_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final language = LanguageController();
  final settings = SettingsController();
  await Future.wait([language.load(), settings.load()]);
  runApp(WeatherApp(language: language, settings: settings));
}
