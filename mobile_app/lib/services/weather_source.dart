import '../models/area.dart';

/// The readable forecast page, rather than the HTML/JS data endpoint.
Uri weatherSourceUrl(Area area) {
  if (area.country == 'taiwan') {
    return switch (area.type) {
      'county' => Uri.https('www.cwa.gov.tw', '/V8/C/W/County/County.html', {
        'CID': area.id,
      }),
      'town' => Uri.https('www.cwa.gov.tw', '/V8/C/W/Town/Town.html', {
        'TID': area.id,
      }),
      _ => throw UnsupportedError(area.type),
    };
  }
  if (area.country != 'japan') throw UnsupportedError(area.country);
  final ids = area.ids;
  final path = switch (area.type) {
    'region' => '/forecast/${area.id}/',
    'prefecture' => '/forecast/${ids['region']!}/${area.id}/',
    'municipality' =>
      '/forecast/${ids['region']!}/${ids['prefecture']!}/${ids['weather_3']!.split('_').first}/${area.id}/',
    _ => throw UnsupportedError(area.type),
  };
  return Uri.https('tenki.jp', path);
}
