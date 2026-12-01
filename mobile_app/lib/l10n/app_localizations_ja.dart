// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => '天気予報・警報';

  @override
  String get homeTitle => 'ホーム';

  @override
  String get locationsTitle => '地点選択';

  @override
  String get referencesTitle => '参考情報';

  @override
  String get settingsTitle => '設定';

  @override
  String get addLocation => '地点を追加';

  @override
  String get noLocations => '地点が追加されていません';

  @override
  String get searchLocationHint => '地名を検索（例：東京、台北 信義）';

  @override
  String get clearSearch => '検索をクリア';

  @override
  String get allLocations => 'すべて';

  @override
  String get noMatchingLocations => '該当する地点が見つかりません';

  @override
  String get alreadyAdded => '追加済み';

  @override
  String addNamedLocation(String name) {
    return '$nameを追加';
  }

  @override
  String removeLocation(String name) {
    return '$nameを削除';
  }

  @override
  String get sortLocations => '地点を並べ替え';

  @override
  String get finishSorting => '並べ替えを完了';

  @override
  String get sortHint => '右側のハンドルをドラッグして並べ替え、右上のチェックを押してください。';

  @override
  String get loadLocationsError =>
      '地点を読み込めませんでした。areas.json とアセット設定を確認するか、後でもう一度お試しください。';

  @override
  String get saveLocationsError => '保存できませんでした。もう一度お試しください。';

  @override
  String get retry => '再試行';

  @override
  String get taiwan => '台湾';

  @override
  String get japan => '日本';

  @override
  String get officialWebsite => '公式サイト';

  @override
  String get appInformation => 'アプリ紹介';

  @override
  String get cwaDescription => '台湾の天気予報・気象警報';

  @override
  String get dgpaDescription => '自然災害による出勤・通学停止情報';

  @override
  String get closureInformation => '出勤・通学停止情報';

  @override
  String get openLinkError => 'リンクを開けませんでした。';

  @override
  String get languageTitle => '言語';

  @override
  String get followSystem => '端末の言語に合わせる';

  @override
  String get systemLanguageHint => '端末の優先言語を使用します。非対応の言語の場合は英語を使用します。';

  @override
  String get saveLanguageError => '言語設定を保存できませんでした。もう一度お試しください。';

  @override
  String get appearanceTitle => 'カラーテーマ';

  @override
  String get lightTheme => 'ライト';

  @override
  String get darkTheme => 'ダーク';

  @override
  String get temperatureTitle => '温度の単位';

  @override
  String get celsius => '摂氏（°C）';

  @override
  String get fahrenheit => '華氏（°F）';

  @override
  String get saveSettingsError => '設定を保存できませんでした。もう一度お試しください。';

  @override
  String locationRemoved(String name) {
    return '$nameを削除しました';
  }

  @override
  String get undo => '元に戻す';

  @override
  String get refreshWeather => '天気を更新';

  @override
  String get homeEmpty => '地点タブで地点を追加すると、天気が表示されます。';

  @override
  String get weatherLoadError => '天気を取得できませんでした。';

  @override
  String get weatherWarnings => '警報';

  @override
  String get highTemperature => '最高';

  @override
  String get lowTemperature => '最低';

  @override
  String get rainProbability => '降水確率';

  @override
  String get forecastLocation => '予報の代表地点';

  @override
  String get openWeatherSource => '天気予報の提供元を開く';

  @override
  String get finishAdding => '完了';

  @override
  String locationAdded(String name) {
    return '$nameを追加しました';
  }

  @override
  String get viewAllWarnings => 'すべて見る';

  @override
  String get noTaiwanWarnings => '発表中の気象警報・注意報はありません';

  @override
  String get noActiveWarnings => '発表中の警報・注意報はありません';

  @override
  String affectedWarningAreas(int count) {
    return '$count 地域に警報・注意報';
  }

  @override
  String get earliestWarningImpact => '最も早い影響';

  @override
  String get highestWarningSeverity => '最高レベル';
}
