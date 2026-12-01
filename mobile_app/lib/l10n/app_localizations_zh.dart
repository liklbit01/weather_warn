// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '天氣預報警報';

  @override
  String get homeTitle => '主畫面';

  @override
  String get locationsTitle => '地點選擇';

  @override
  String get referencesTitle => '參考資料';

  @override
  String get settingsTitle => '設定';

  @override
  String get addLocation => '添加地點';

  @override
  String get noLocations => '尚未添加地點';

  @override
  String get searchLocationHint => '搜尋地名，例如：東京、台北 信義';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get allLocations => '全部';

  @override
  String get noMatchingLocations => '找不到符合的地點';

  @override
  String get alreadyAdded => '已添加';

  @override
  String addNamedLocation(String name) {
    return '添加 $name';
  }

  @override
  String removeLocation(String name) {
    return '移除 $name';
  }

  @override
  String get sortLocations => '排序地點';

  @override
  String get finishSorting => '完成排序';

  @override
  String get sortHint => '拖曳右側把手來排序，完成後點右上角勾號。';

  @override
  String get loadLocationsError => '無法載入地點，請確認 areas.json 與 assets 設定，或稍後重試。';

  @override
  String get saveLocationsError => '儲存失敗，請重試。';

  @override
  String get retry => '重試';

  @override
  String get taiwan => '台灣';

  @override
  String get japan => '日本';

  @override
  String get officialWebsite => '官網';

  @override
  String get appInformation => 'APP介紹';

  @override
  String get cwaDescription => '台灣天氣預報與警特報';

  @override
  String get dgpaDescription => '天然災害停止上班及上課情形';

  @override
  String get closureInformation => '停班停課資訊';

  @override
  String get openLinkError => '無法開啟連結。';

  @override
  String get languageTitle => '語言';

  @override
  String get followSystem => '跟隨手機設定';

  @override
  String get systemLanguageHint => '使用手機的主要語言；不支援的語言一律使用英文。';

  @override
  String get saveLanguageError => '無法儲存語言設定，請重試。';

  @override
  String get appearanceTitle => '顏色設定';

  @override
  String get lightTheme => '淺色';

  @override
  String get darkTheme => '深色';

  @override
  String get temperatureTitle => '溫度設定';

  @override
  String get celsius => '攝氏（°C）';

  @override
  String get fahrenheit => '華氏（°F）';

  @override
  String get saveSettingsError => '無法儲存設定，請重試。';

  @override
  String locationRemoved(String name) {
    return '已移除 $name';
  }

  @override
  String get undo => '復原';

  @override
  String get refreshWeather => '更新天氣';

  @override
  String get homeEmpty => '請到地點選擇頁添加地點，即可查看天氣。';

  @override
  String get weatherLoadError => '無法載入天氣。';

  @override
  String get weatherWarnings => '警報';

  @override
  String get highTemperature => '最高';

  @override
  String get lowTemperature => '最低';

  @override
  String get rainProbability => '降雨機率';

  @override
  String get forecastLocation => '預報代表地點';

  @override
  String get openWeatherSource => '開啟天氣預報來源';

  @override
  String get finishAdding => '完成';

  @override
  String locationAdded(String name) {
    return '已加入 $name';
  }

  @override
  String get viewAllWarnings => '查看全部';

  @override
  String get noTaiwanWarnings => '目前無天氣警特報';

  @override
  String get noActiveWarnings => '目前無警報或注意報';

  @override
  String affectedWarningAreas(int count) {
    return '$count 個分區有警報或注意報';
  }

  @override
  String get earliestWarningImpact => '最早影響';

  @override
  String get highestWarningSeverity => '最高等級';
}
