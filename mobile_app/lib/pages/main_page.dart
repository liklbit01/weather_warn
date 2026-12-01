import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../controllers/locations_controller.dart';
import '../controllers/language_controller.dart';
import '../controllers/settings_controller.dart';
import 'home_page.dart';
import 'locations_page.dart';
import 'references_page.dart';
import 'settings_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key, required this.language, required this.settings});
  final LanguageController language;
  final SettingsController settings;
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;
  final locations = LocationsController();
  @override
  void initState() {
    super.initState();
    locations.load();
  }
  @override
  void dispose() {
    locations.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: index, children: [
      HomePage(locations: locations, settings: widget.settings), LocationsPage(controller: locations),
      const ReferencesPage(), SettingsPage(language: widget.language, settings: widget.settings),
    ]),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: AppLocalizations.of(context)!.homeTitle),
        NavigationDestination(icon: Icon(Icons.location_on_outlined), selectedIcon: Icon(Icons.location_on), label: AppLocalizations.of(context)!.locationsTitle),
        NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info), label: AppLocalizations.of(context)!.referencesTitle),
        NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: AppLocalizations.of(context)!.settingsTitle),
      ],
    ),
  );
}

