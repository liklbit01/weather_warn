// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Weather Forecast & Alerts';

  @override
  String get homeTitle => 'Home';

  @override
  String get locationsTitle => 'Locations';

  @override
  String get referencesTitle => 'References';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get addLocation => 'Add location';

  @override
  String get noLocations => 'No locations added';

  @override
  String get searchLocationHint => 'Search locations, e.g. 東京 or 台北 信義';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get allLocations => 'All';

  @override
  String get noMatchingLocations => 'No matching locations';

  @override
  String get alreadyAdded => 'Already added';

  @override
  String addNamedLocation(String name) {
    return 'Add $name';
  }

  @override
  String removeLocation(String name) {
    return 'Remove $name';
  }

  @override
  String get sortLocations => 'Sort locations';

  @override
  String get finishSorting => 'Finish sorting';

  @override
  String get sortHint =>
      'Drag the handles on the right to reorder, then tap the check mark.';

  @override
  String get loadLocationsError =>
      'Could not load locations. Check areas.json and the asset configuration, or try again later.';

  @override
  String get saveLocationsError => 'Could not save changes. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get taiwan => 'Taiwan';

  @override
  String get japan => 'Japan';

  @override
  String get officialWebsite => 'Website';

  @override
  String get appInformation => 'App';

  @override
  String get cwaDescription => 'Taiwan weather forecasts and warnings';

  @override
  String get dgpaDescription =>
      'Work and school closures due to natural disasters';

  @override
  String get closureInformation => 'Closure information';

  @override
  String get openLinkError => 'Could not open the link.';

  @override
  String get languageTitle => 'Language';

  @override
  String get followSystem => 'Follow device language';

  @override
  String get systemLanguageHint =>
      'Use the primary device language. Unsupported languages use English.';

  @override
  String get saveLanguageError =>
      'Could not save the language. Please try again.';

  @override
  String get appearanceTitle => 'Color theme';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get temperatureTitle => 'Temperature unit';

  @override
  String get celsius => 'Celsius (°C)';

  @override
  String get fahrenheit => 'Fahrenheit (°F)';

  @override
  String get saveSettingsError => 'Could not save settings. Please try again.';

  @override
  String locationRemoved(String name) {
    return 'Removed $name';
  }

  @override
  String get undo => 'Undo';

  @override
  String get refreshWeather => 'Refresh weather';

  @override
  String get homeEmpty =>
      'Add locations on the Locations tab to see their weather.';

  @override
  String get weatherLoadError => 'Could not load weather.';

  @override
  String get weatherWarnings => 'Weather warnings';

  @override
  String get highTemperature => 'High';

  @override
  String get lowTemperature => 'Low';

  @override
  String get rainProbability => 'Rain probability';

  @override
  String get forecastLocation => 'Forecast location';

  @override
  String get openWeatherSource => 'Open weather forecast source';

  @override
  String get finishAdding => 'Done';

  @override
  String locationAdded(String name) {
    return 'Added $name';
  }

  @override
  String get viewAllWarnings => 'View all';

  @override
  String get noTaiwanWarnings => 'No active weather warnings or advisories';

  @override
  String get noActiveWarnings => 'No active warnings or advisories';

  @override
  String affectedWarningAreas(int count) {
    return '$count affected areas';
  }

  @override
  String get earliestWarningImpact => 'Earliest impact';

  @override
  String get highestWarningSeverity => 'Highest severity';
}
