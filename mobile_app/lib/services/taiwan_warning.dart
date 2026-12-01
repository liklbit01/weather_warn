import 'dart:convert';

enum TaiwanWarningColor {
  yellow('黃色燈號'),
  orange('橙色燈號'),
  red('紅色燈號'),
  purple('紫色燈號'),
  green('綠色燈號');

  const TaiwanWarningColor(this.label);
  final String label;
}

class TaiwanWarning {
  const TaiwanWarning(
    this.title,
    this.url, {
    this.color,
    this.detail = '',
    this.affectedTowns = const [],
  });

  final String title;
  final Uri url;
  final TaiwanWarningColor? color;
  final String detail;
  final List<String> affectedTowns;
}

const taiwanWarningDataUrl = 'https://www.cwa.gov.tw/Data/js/warn';

const _titles = {
  'W21': '陸上颱風警報',
  'W25': '陸上強風特報',
  'W26': '雨量特報',
  'W27': '濃霧特報',
  'W28': '低溫特報',
  'W29': '高溫資訊',
  'W33': '大雷雨即時訊息',
};

// Levels follow Info_Warning.js (WarnLevel and WarningColor).
// Thresholds follow the legends on the corresponding CWA warning pages.
const _gradedColors = [
  TaiwanWarningColor.yellow,
  TaiwanWarningColor.orange,
  TaiwanWarningColor.red,
  TaiwanWarningColor.purple,
];

const _rainTitles = ['大雨特報', '豪雨特報', '大豪雨特報', '超大豪雨特報'];

const _criteria = {
  'W25': [
    '平均風6級以上或陣風8級以上',
    '平均風9級以上或陣風11級以上',
    '平均風12級以上或陣風14級以上',
  ],
  'W26': [
    '24小時雨量達80毫米，或1小時達40毫米',
    '24小時雨量達200毫米，或3小時達100毫米',
    '24小時雨量達350毫米，或3小時達200毫米',
    '24小時雨量達500毫米',
  ],
  'W28': [
    '平地最低氣溫10°C以下',
    '平地最低氣溫6°C以下，或最低10°C以下且連續24小時氣溫12°C以下',
    '平地連續24小時氣溫6°C以下',
  ],
  'W29': [
    '氣溫達36°C以上',
    '氣溫達38°C以上，或氣溫達36°C以上且持續3日以上',
    '氣溫達38°C以上且持續3日以上',
  ],
};

const _singleColors = {
  'W21': TaiwanWarningColor.red,
  'W27': TaiwanWarningColor.green,
};

/// CWA publishes literal objects using single quotes. Only the geographic
/// table and the active-code list are parsed. The scripts are never executed.
Object? _readLiteral(String body, String name, String pattern) {
  final match = RegExp('var\\s+$name\\s*=\\s*($pattern)\\s*;').firstMatch(body);
  if (match == null) throw FormatException('CWA $name missing');
  return jsonDecode(match[1]!.replaceAll("'", '"'));
}

List<TaiwanWarning> parseTaiwanWarnings({
  required String content,
  required String geography,
  required String locationId,
  required bool isTown,
  String? townGeography,
  Map<String, String> townNames = const {},
}) {
  final active = _readLiteral(content, 'WarnAll', r'\[[^\]]*\]');
  if (active is! List || active.any((code) => code is! String)) {
    throw const FormatException('Invalid CWA warning list');
  }
  final geographicTable = _readLiteral(geography, 'WarnTown', r'\{[\s\S]*?\}');
  final location = geographicTable is Map ? geographicTable[locationId] : null;
  final lists = switch (location) {
    List() when isTown => [location],
    Map() when !isTown && location['T'] is List => location.values,
    _ => throw FormatException('CWA warning location missing: $locationId'),
  };

  final selected = <String, int>{};
  for (final list in lists) {
    if (list is! List || list.any((code) => code is! String)) {
      throw const FormatException('Invalid CWA geographic warning list');
    }
    for (final code in list.cast<String>()) {
      final parts = code.split('-');
      final id = parts.first;
      if (!_titles.containsKey(id) || !active.contains(id)) continue;
      final level = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
      if (level > (selected[id] ?? -1)) selected[id] = level;
    }
  }

  final townsByWarning = <String, List<String>>{};
  if (!isTown && selected.isNotEmpty && townGeography != null) {
    final towns = _readLiteral(townGeography, 'WarnTown', r'\{[\s\S]*?\}');
    if (towns is! Map) {
      throw const FormatException('Invalid CWA town warning table');
    }
    for (final town in townNames.entries) {
      final codes = towns[town.key];
      if (codes == null) continue;
      if (codes is! List || codes.any((code) => code is! String)) {
        throw const FormatException('Invalid CWA town warning list');
      }
      final types =
          codes.cast<String>().map((code) => code.split('-').first).toSet();
      for (final id in types.where(selected.containsKey)) {
        (townsByWarning[id] ??= []).add(town.value);
      }
    }
  }

  return [
    for (final id in active.cast<String>().toSet())
      if (selected.containsKey(id))
        _warning(id, selected[id]!, townsByWarning[id] ?? const []),
  ];
}

TaiwanWarning _warning(String id, int level, List<String> affectedTowns) {
  final url = Uri.https('www.cwa.gov.tw', '/V8/C/P/Warning/$id.html');
  final title = _titles[id]!;
  final criteria = _criteria[id];
  final index = level - 1;
  if (criteria != null && index >= 0 && index < criteria.length) {
    final color = _gradedColors[index];
    return TaiwanWarning(
      id == 'W26' ? _rainTitles[index] : title,
      url,
      color: color,
      detail: '${color.label} · ${criteria[index]}',
      affectedTowns: affectedTowns,
    );
  }

  // W33's suffix is an event number. The CWA color table has no W33 entry.
  final color = _singleColors[id];
  return TaiwanWarning(title, url,
      color: color, detail: color?.label ?? '', affectedTowns: affectedTowns);
}
