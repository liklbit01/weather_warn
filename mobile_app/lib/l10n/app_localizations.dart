import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('zh')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Weather Forecast & Alerts'**
  String get appTitle;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @locationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locationsTitle;

  /// No description provided for @referencesTitle.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get referencesTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @addLocation.
  ///
  /// In en, this message translates to:
  /// **'Add location'**
  String get addLocation;

  /// No description provided for @noLocations.
  ///
  /// In en, this message translates to:
  /// **'No locations added'**
  String get noLocations;

  /// No description provided for @searchLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Search locations, e.g. 東京 or 台北 信義'**
  String get searchLocationHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLocations;

  /// No description provided for @noMatchingLocations.
  ///
  /// In en, this message translates to:
  /// **'No matching locations'**
  String get noMatchingLocations;

  /// No description provided for @alreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get alreadyAdded;

  /// No description provided for @addNamedLocation.
  ///
  /// In en, this message translates to:
  /// **'Add {name}'**
  String addNamedLocation(String name);

  /// No description provided for @removeLocation.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeLocation(String name);

  /// No description provided for @sortLocations.
  ///
  /// In en, this message translates to:
  /// **'Sort locations'**
  String get sortLocations;

  /// No description provided for @finishSorting.
  ///
  /// In en, this message translates to:
  /// **'Finish sorting'**
  String get finishSorting;

  /// No description provided for @sortHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the handles on the right to reorder, then tap the check mark.'**
  String get sortHint;

  /// No description provided for @loadLocationsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load locations. Check areas.json and the asset configuration, or try again later.'**
  String get loadLocationsError;

  /// No description provided for @saveLocationsError.
  ///
  /// In en, this message translates to:
  /// **'Could not save changes. Please try again.'**
  String get saveLocationsError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @taiwan.
  ///
  /// In en, this message translates to:
  /// **'Taiwan'**
  String get taiwan;

  /// No description provided for @japan.
  ///
  /// In en, this message translates to:
  /// **'Japan'**
  String get japan;

  /// No description provided for @officialWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get officialWebsite;

  /// No description provided for @appInformation.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get appInformation;

  /// No description provided for @cwaDescription.
  ///
  /// In en, this message translates to:
  /// **'Taiwan weather forecasts and warnings'**
  String get cwaDescription;

  /// No description provided for @dgpaDescription.
  ///
  /// In en, this message translates to:
  /// **'Work and school closures due to natural disasters'**
  String get dgpaDescription;

  /// No description provided for @closureInformation.
  ///
  /// In en, this message translates to:
  /// **'Closure information'**
  String get closureInformation;

  /// No description provided for @openLinkError.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get openLinkError;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @followSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow device language'**
  String get followSystem;

  /// No description provided for @systemLanguageHint.
  ///
  /// In en, this message translates to:
  /// **'Use the primary device language. Unsupported languages use English.'**
  String get systemLanguageHint;

  /// No description provided for @saveLanguageError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the language. Please try again.'**
  String get saveLanguageError;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get appearanceTitle;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @temperatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Temperature unit'**
  String get temperatureTitle;

  /// No description provided for @celsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius (°C)'**
  String get celsius;

  /// No description provided for @fahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit (°F)'**
  String get fahrenheit;

  /// No description provided for @saveSettingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings. Please try again.'**
  String get saveSettingsError;

  /// No description provided for @locationRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed {name}'**
  String locationRemoved(String name);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @refreshWeather.
  ///
  /// In en, this message translates to:
  /// **'Refresh weather'**
  String get refreshWeather;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add locations on the Locations tab to see their weather.'**
  String get homeEmpty;

  /// No description provided for @weatherLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load weather.'**
  String get weatherLoadError;

  /// No description provided for @weatherWarnings.
  ///
  /// In en, this message translates to:
  /// **'Weather warnings'**
  String get weatherWarnings;

  /// No description provided for @highTemperature.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get highTemperature;

  /// No description provided for @lowTemperature.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get lowTemperature;

  /// No description provided for @rainProbability.
  ///
  /// In en, this message translates to:
  /// **'Rain probability'**
  String get rainProbability;

  /// No description provided for @forecastLocation.
  ///
  /// In en, this message translates to:
  /// **'Forecast location'**
  String get forecastLocation;

  /// No description provided for @openWeatherSource.
  ///
  /// In en, this message translates to:
  /// **'Open weather forecast source'**
  String get openWeatherSource;

  /// No description provided for @finishAdding.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get finishAdding;

  /// No description provided for @locationAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}'**
  String locationAdded(String name);

  /// No description provided for @viewAllWarnings.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllWarnings;

  /// No description provided for @noTaiwanWarnings.
  ///
  /// In en, this message translates to:
  /// **'No active weather warnings or advisories'**
  String get noTaiwanWarnings;

  /// No description provided for @noActiveWarnings.
  ///
  /// In en, this message translates to:
  /// **'No active warnings or advisories'**
  String get noActiveWarnings;

  /// No description provided for @affectedWarningAreas.
  ///
  /// In en, this message translates to:
  /// **'{count} affected areas'**
  String affectedWarningAreas(int count);

  /// No description provided for @earliestWarningImpact.
  ///
  /// In en, this message translates to:
  /// **'Earliest impact'**
  String get earliestWarningImpact;

  /// No description provided for @highestWarningSeverity.
  ///
  /// In en, this message translates to:
  /// **'Highest severity'**
  String get highestWarningSeverity;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
