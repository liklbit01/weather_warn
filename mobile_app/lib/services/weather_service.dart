import 'dart:convert';

import 'package:html/parser.dart' as html;
import 'package:html/dom.dart';
import 'package:http/http.dart' as http;

import '../models/area.dart';
import 'japan_warning.dart';
import 'taiwan_warning.dart';
import 'weather_source.dart';

class WeatherData {
  const WeatherData({
    required this.description,
    required this.high,
    required this.low,
    this.highF,
    this.lowF,
    this.rain,
    this.icon,
    this.representative,
    this.period,
  });
  final String description;
  final double? high, low, highF, lowF;
  final int? rain;
  final String? icon, representative, period;
}

/// Shared in-flight requests and a ten-minute page cache avoid fetching the
/// same national/county page once per card. Failed requests are never cached.
class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  final _cache = <String, ({DateTime time, String body})>{};
  final _pending = <String, Future<String>>{};
  void clear() => _cache.clear();
  void dispose() => _client.close();
  Future<String> _get(String url) async {
    final cached = _cache[url];
    if (cached != null &&
        DateTime.now().difference(cached.time).inMinutes < 10) {
      return cached.body;
    }
    return _pending.putIfAbsent(url, () async {
      try {
        final response = await _client
            .get(Uri.parse(url))
            .timeout(const Duration(seconds: 20));
        if (response.statusCode != 200)
          throw Exception('HTTP ${response.statusCode}');
        final body = utf8.decode(response.bodyBytes);
        _cache[url] = (time: DateTime.now(), body: body);
        return body;
      } finally {
        _pending.remove(url);
      }
    });
  }

  static double? number(String? value) => double.tryParse(value?.trim() ?? '');
  static int? probability(String? value) {
    final match = RegExp(r'\d+').firstMatch(value ?? '');
    return match == null ? null : int.tryParse(match[0]!);
  }

  Future<List<JapanWarning>> fetchPrefectureWarnings(Area prefecture) async {
    final region = prefecture.ids['region'];
    final source = Uri.https(
      'tenki.jp',
      '/bousai/warn/$region/${prefecture.id}/',
    );
    return parsePrefectureWarnings(await _get(source.toString()), source);
  }

  Future<JapanWarning> fetchWarningTimeline(JapanWarning warning) async {
    if (warning.title.isEmpty) return warning;
    final body = await _get(warning.url.toString());
    return selectJapanWarningTimeline(body, warning);
  }

  Future<List<JapanWarning>> fetchJapanWarnings(Area area) async {
    final source = weatherSourceUrl(area);
    final notices = parseJapanWarnings(await _get(source.toString()), source);
    final subdivisions = <String, JapanWarning>{
      for (final entry in area.warningAreas.entries)
        entry.key: JapanWarning(
          entry.value,
          '',
          Uri.https(
            'tenki.jp',
            '/bousai/warn/${area.ids['region']}/${area.ids['prefecture']}/${entry.key}/',
          ),
        ),
      ...notices,
    };
    return Future.wait(
      subdivisions.values.map((warning) async {
        if (warning.title.isEmpty) return warning;
        try {
          return await fetchWarningTimeline(warning);
        } on Exception {
          return warning;
        }
      }),
    );
  }

  Future<List<TaiwanWarning>> fetchTaiwanWarnings(Area area) async {
    final isTown = area.type == 'town';
    final countyId = isTown ? area.ids['county'] : area.id;
    if (countyId == null || !RegExp(r'^\d{2,5}$').hasMatch(countyId)) {
      throw const FormatException('Invalid CWA county ID');
    }
    final geography = isTown ? countyId : 'Taiwan';
    final townNames = {
      if (!isTown)
        for (final town in area.children.where((child) => child.type == 'town'))
          town.id: town.name,
    };
    final bodies = await Future.wait([
      _get('$taiwanWarningDataUrl/Warning_Content.js'),
      _get('$taiwanWarningDataUrl/Warning_$geography.js'),
      if (townNames.isNotEmpty)
        _get('$taiwanWarningDataUrl/Warning_$countyId.js'),
    ]);
    return parseTaiwanWarnings(
      content: bodies[0],
      geography: bodies[1],
      locationId: area.id,
      isTown: isTown,
      townGeography: bodies.length > 2 ? bodies[2] : null,
      townNames: townNames,
    );
  }

  Future<WeatherData> fetch(Area area) async {
    if (area.country == 'taiwan' && area.type == 'town') {
      final tid = area.id;
      if (!RegExp(r'^\d{7}$').hasMatch(tid)) {
        throw const FormatException('Invalid town ID');
      }
      const base = 'https://www.cwa.gov.tw/V8/C/W/Town/MOD';
      final bodies = await Future.wait([
        _get('$base/Week/${tid}_Week_PC.html'),
        _get('$base/3hr/${tid}_3hr_PC.html'),
      ]);
      return parseTaiwanTown(bodies[0], bodies[1]);
    }
    if (area.country == 'taiwan') {
      return parseTaiwan(
        await _get('https://www.cwa.gov.tw/Data/js/TableData_36hr_County_C.js'),
        area,
      );
    }
    final ids = area.ids;
    final region = ids['region']!;
    final prefecture = ids['prefecture'];
    final municipality = area.type == 'municipality';
    final path = switch (area.type) {
      'region' => '/',
      'prefecture' => '/forecast/$region/',
      'municipality' =>
        '/forecast/$region/$prefecture/${ids['weather_3']!.split('_').first}/${area.id}/',
      _ => throw UnsupportedError(area.type),
    };
    return parseJapan(await _get('https://tenki.jp$path'), area, municipality);
  }

  static WeatherData parseJapan(String body, Area area, bool municipality) {
    final doc = html.parse(body);
    final target = municipality
        ? null
        : area.type == 'region'
        ? '/forecast/${area.id}/'
        : '/forecast/${area.ids['region']}/${area.id}/';
    final root = municipality
        ? doc.querySelector('section.today-weather')
        : doc.querySelector('#forecast-map a[href="$target"]');
    if (root == null) throw const FormatException('Forecast missing');
    final image = root.querySelector(
      municipality ? '.weather-icon img' : 'img.forecast-image',
    );
    final cells = root.querySelectorAll('.rain-probability td');
    int? rain;
    for (final cell in cells) {
      rain = probability(cell.text);
      if (rain != null) break;
    }
    final representative = municipality
        ? null
        : root.nodes
              .where((node) => node.nodeType == 3)
              .map((node) => node.text ?? '')
              .join()
              .trim();
    final src = image?.attributes['src'];
    return WeatherData(
      description: image?.attributes['alt'] ?? '',
      icon: src == null
          ? null
          : Uri.parse('https://tenki.jp').resolve(src).toString(),
      high: number(
        root
            .querySelector(
              municipality ? '.high-temp.temp .value' : '.max-temp',
            )
            ?.text,
      ),
      low: number(
        root
            .querySelector(municipality ? '.low-temp.temp .value' : '.min-temp')
            ?.text,
      ),
      rain: municipality
          ? rain
          : probability(root.querySelector('.prob-precip')?.text),
      representative: representative,
    );
  }

  /// Request the page's HTML modules directly; Town.html itself has empty
  /// tables until JavaScript loads them. Week supplies day/night extrema,
  /// while the first 3hr rain cell has its own, shorter forecast interval.
  static WeatherData parseTaiwanTown(String weekBody, String rainBody) {
    final week = html.parse('<table>$weekBody</table>');
    final hourly = html.parse('<table>$rainBody</table>');
    final wx = week.querySelector('td[headers~="PC7_Wx"] img');
    final high = week.querySelector('td[headers~="PC7_MaxT"]');
    final low = week.querySelector('td[headers~="PC7_MinT"]');
    final rainCell = hourly.querySelector('td[headers~="PC3_Po"]');
    if (wx == null || high == null || low == null || rainCell == null) {
      throw const FormatException('Town forecast module missing');
    }
    final src = wx.attributes['src'];
    final description =
        wx.attributes['title'] ??
        (wx.attributes['alt'] ?? '').replaceFirst('天氣圖示，', '');
    double? temperature(Element cell, String unit) =>
        number(cell.querySelector('.tem-$unit')?.text);
    // Keep source labels for both intervals; rain is not a day/night average.
    final headers = (high.attributes['headers'] ?? '').split(' ');
    final dateId = headers
        .where((id) => RegExp(r'^PC7_D\d+$').hasMatch(id))
        .firstOrNull;
    final timeId = headers
        .where((id) => RegExp(r'^PC7_D\d+[DN]$').hasMatch(id))
        .firstOrNull;
    final date = dateId == null ? '' : week.getElementById(dateId)?.text ?? '';
    final time = timeId == null ? '' : week.getElementById(timeId)?.text ?? '';
    final rainHeaders = (rainCell.attributes['headers'] ?? '').split(' ');
    final rainDateId = rainHeaders
        .where((id) => RegExp(r'^PC3_D\d+$').hasMatch(id))
        .firstOrNull;
    final rainDate = rainDateId == null
        ? ''
        : hourly.getElementById(rainDateId)?.text ?? '';
    final hours = rainHeaders
        .where((id) => RegExp(r'^PC3_D\d+H\d+$').hasMatch(id))
        .map((id) => id.split('H').last)
        .toList();
    final rainPeriod = hours.isEmpty
        ? ''
        : '${hours.first}～${int.parse(hours.last) + 1}時';
    return WeatherData(
      description: description,
      high: temperature(high, 'C'),
      low: temperature(low, 'C'),
      highF: temperature(high, 'F'),
      lowF: temperature(low, 'F'),
      rain: probability(rainCell.text),
      icon: src == null
          ? null
          : Uri.parse('https://www.cwa.gov.tw').resolve(src).toString(),
      period: '$date $time · 降雨機率 $rainDate $rainPeriod'.trim(),
    );
  }

  static WeatherData parseTaiwan(String body, Area area) {
    // This endpoint is a literal object assignment, never execute downloaded JS.
    final match = RegExp(r'var\s+TableData_36hr\s*=\s*(\{[\s\S]*?\})\s*;')
        .firstMatch(body);
    if (match == null) throw const FormatException('County table missing');
    final data =
        jsonDecode(match[1]!.replaceAll("'", '"')) as Map<String, dynamic>;
    final rows = data[area.id] as List<dynamic>?;
    if (rows == null || rows.isEmpty)
      throw const FormatException('County missing');
    final row = rows.first as Map<String, dynamic>;
    final temp = row['Temp'] as Map<String, dynamic>;
    double? t(String unit, String bound) =>
        number(temp[unit]?[bound]?.toString());
    final code = row['Wx_Icon'].toString().padLeft(2, '0');
    final dayOrNight = row['Type'] == 'TN' ? 'night' : 'day';
    return WeatherData(
      description: row['Wx']?.toString() ?? '',
      high: t('C', 'H'),
      low: t('C', 'L'),
      highF: t('F', 'H'),
      lowF: t('F', 'L'),
      rain: probability(row['PoP']?.toString()),
      period: row['TimeRange']?.toString(),
      icon:
          'https://www.cwa.gov.tw/V8/assets/img/weather_icons/weathers/svg_icon/$dayOrNight/$code.svg',
    );
  }
}
