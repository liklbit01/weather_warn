import 'package:flutter/material.dart';
import 'controllers/language_controller.dart';
import 'controllers/settings_controller.dart';
import 'l10n/app_localizations.dart';
import 'pages/main_page.dart';

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key, required this.language, required this.settings});
  final LanguageController language;
  final SettingsController settings;
  @override
  State<WeatherApp> createState() => _WeatherAppState();
}
class _WeatherAppState extends State<WeatherApp> {
  @override
  void dispose() {
    widget.language.dispose();
    widget.settings.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.language, widget.settings]),
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [
        Locale('en'), LanguageController.traditionalChinese, Locale('ja'),
      ],
      locale: widget.language.locale,
      localeListResolutionCallback: (locales, supported) =>
          widget.language.locale ?? LanguageController.resolveSystem(locales),
      theme: ThemeData(useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
      darkTheme: ThemeData(useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue, brightness: Brightness.dark)),
      themeMode: widget.settings.themeMode,
      home: MainPage(language: widget.language, settings: widget.settings),
    ),
  );
}
