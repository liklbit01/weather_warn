import 'package:html/parser.dart' as html;

class JapanWarning {
  const JapanWarning(
    this.area,
    this.title,
    this.url, {
    this.timeline = const [],
    this.titles = const {},
  });

  final String area;
  final String title;
  final Uri url;
  final List<String> timeline;
  final Map<String, int> titles;

  JapanWarning withTimeline(List<String> values) =>
      JapanWarning(area, title, url, timeline: values, titles: titles);
}

Map<String, JapanWarning> parseJapanWarnings(String body, Uri source) {
  final doc = html.parse(body);
  final warnings = <String, JapanWarning>{};
  for (final link in doc.querySelectorAll(
    '.common-warn-notice-box a.common-warn-notice[href]',
  )) {
    final url = source.resolve(link.attributes['href']!);
    if (url.scheme != 'https' ||
        url.host != 'tenki.jp' ||
        !url.path.startsWith('/bousai/warn/'))
      continue;
    var bestTitle = '';
    final titles = <String, int>{};
    var bestLevel = 0;
    final area = link.querySelector('.warn-notice-title')?.text.trim() ?? '';
    for (final entry in link.querySelectorAll(
      '.warn-notice-entries .tip-warn',
    )) {
      final title = entry.text.trim();
      if (title.isEmpty) continue;
      var severity = 0;
      for (var level = 5; level >= 2; level--) {
        if (entry.classes.contains('warn-lv$level')) {
          severity = level;
          break;
        }
      }
      if (severity > (titles[title] ?? -1)) titles[title] = severity;
      if (severity > bestLevel) {
        bestTitle = title;
        bestLevel = severity;
      }
    }
    final parts = url.pathSegments.where((part) => part.isNotEmpty);
    if (titles.isNotEmpty && parts.length == 5) {
      warnings[parts.last] = JapanWarning(
        area.replaceFirst(RegExp(r'の警報・注意報$'), ''),
        bestTitle,
        url,
        titles: Map.unmodifiable(titles),
      );
    }
  }
  return warnings;
}

String _hazard(String title) => title
    .trim()
    .replaceFirst(RegExp(r'^レベル\s*[2-5２-５]\s*'), '')
    .replaceFirst(RegExp(r'(特別警報|危険警報|警報|注意報)$'), '')
    .trim();

typedef _WarningSlot = ({
  int index,
  int level,
  String text,
  DateTime? start,
  DateTime? end,
});

List<_WarningSlot> _warningSlots(String body, String title, DateTime japanNow) {
  final doc = html.parse(body);
  final table = doc.querySelector('table.tt-table');
  if (table == null) return const [];
  final days = [
    for (final day in table.querySelectorAll('thead .tt-day'))
      for (
        var i = 0;
        i < (int.tryParse(day.attributes['colspan'] ?? '') ?? 1);
        i++
      )
        day.text.trim(),
  ];
  final times = table.querySelectorAll('thead .tt-time-cell');
  if (days.length != times.length || times.isEmpty) return const [];
  final hazard = _hazard(title);
  var unit = '';
  for (final row in doc.querySelectorAll('.explain-table tr')) {
    final cells = row.querySelectorAll('td');
    if (cells.length < 3) continue;
    final hazards = cells.first.text
        .replaceAll(RegExp(r'（[^）]*）|\([^)]*\)'), '')
        .split('・')
        .map(_hazard);
    if (hazards.contains(hazard)) {
      unit = cells.last.text.trim();
      break;
    }
  }
  const levels = {'tc-yellow': 2, 'tc-red': 3, 'tc-purple': 4, 'tc-black': 5};
  final slots = <_WarningSlot>[];
  final dates = [for (final day in days) _forecastDate(day, japanNow)];
  var currentHazard = '';
  var rowsRemaining = 0;
  for (final row in table.querySelectorAll('tbody tr')) {
    final label = row.querySelector('.tt-warn-label');
    if (label != null) {
      currentHazard = _hazard(label.text);
      rowsRemaining = int.tryParse(label.attributes['rowspan'] ?? '') ?? 1;
    }
    if (rowsRemaining <= 0) continue;
    rowsRemaining--;
    if (currentHazard != hazard) continue;
    final sublabel = row.querySelector('.tt-sub-label')?.text.trim() ?? '';
    var index = 0;
    for (final cell in row.querySelectorAll('td.tt-cell')) {
      final start = index;
      index += int.tryParse(cell.attributes['colspan'] ?? '') ?? 1;
      if (start >= times.length) break;
      for (final entry in levels.entries) {
        if (!cell.classes.contains(entry.key)) continue;
        final value = cell.text.trim();
        final humidity = currentHazard == '乾燥'
            ? RegExp(r'^(\d+(?:\.\d+)?)\s*/\s*(\d+(?:\.\d+)?)$')
                .firstMatch(value)
            : null;
        final valueText = humidity == null
            ? '$value$unit'
            : '実効湿度${humidity[1]}% 最小湿度${humidity[2]}%';
        final time = times[start].text.trim();
        final label = switch (entry.value) {
          5 => '特別警報',
          4 => '危険警報',
          3 => '警報',
          _ => '注意報',
        };
        final details = [
          label,
          '${days[start]}$time時',
          if (sublabel.isNotEmpty) sublabel,
          if (value.isNotEmpty && value != '—' && value != '-') valueText,
        ].join(' ');
        final last = index.clamp(start + 1, times.length).toInt() - 1;
        slots.add((
          index: start,
          level: entry.value,
          text: details,
          start: _slotBoundary(dates[start], time, end: false),
          end: _slotBoundary(dates[last], times[last].text.trim(), end: true),
        ));
        break;
      }
    }
  }
  return slots;
}

DateTime? _forecastDate(String label, DateTime japanNow) {
  final match = RegExp(r'(?:(\d{1,2})月)?(\d{1,2})日').firstMatch(label);
  if (match == null) return null;
  final day = int.parse(match[2]!);
  final month = int.tryParse(match[1] ?? '');
  DateTime? closest;
  for (var offset = -1; offset <= 1; offset++) {
    final candidate = DateTime.utc(japanNow.year, japanNow.month + offset, day);
    if (candidate.day != day || (month != null && candidate.month != month))
      continue;
    if (closest == null ||
        candidate.difference(japanNow).abs() <
            closest.difference(japanNow).abs()) {
      closest = candidate;
    }
  }
  return closest;
}

DateTime? _slotBoundary(DateTime? date, String hours, {required bool end}) {
  if (date == null) return null;
  final match = RegExp(r'^(\d{1,2})\s*[-–〜～]\s*(\d{1,2})$').firstMatch(hours);
  if (match == null) return null;
  final startHour = int.parse(match[1]!);
  final endHour = int.parse(match[2]!);
  if (startHour > 23 || endHour > 24) return null;
  final hour = end ? (endHour < startHour ? endHour + 24 : endHour) : startHour;
  return date.add(Duration(hours: hour));
}

JapanWarning selectJapanWarningTimeline(
  String body,
  JapanWarning warning, {
  DateTime? now,
}) {
  if (warning.titles.isEmpty) return warning;
  // UTC-shaped values represent Japan wall-clock time independently of device zone.
  final japanNow = (now ?? DateTime.now()).toUtc().add(
    const Duration(hours: 9),
  );
  ({String hazard, _WarningSlot slot})? earliest;
  ({String hazard, _WarningSlot slot})? highest;

  for (final hazard in warning.titles.keys.map(_hazard).toSet()) {
    for (final slot in _warningSlots(body, hazard, japanNow)) {
      final start = slot.start;
      final end = slot.end;
      if (start == null ||
          end == null ||
          !end.isAfter(start) ||
          !end.isAfter(japanNow))
        continue;
      final first = earliest?.slot;
      final peak = highest?.slot;
      final candidate = (hazard: hazard, slot: slot);
      if (first == null ||
          start.isBefore(first.start!) ||
          (start.isAtSameMomentAs(first.start!) && slot.level > first.level)) {
        earliest = candidate;
      }
      if (peak == null ||
          slot.level > peak.level ||
          (slot.level == peak.level && start.isBefore(peak.start!))) {
        highest = candidate;
      }
    }
  }
  if (earliest == null || highest == null)
    return warning.withTimeline(const []);
  return warning.withTimeline([
    '${earliest.hazard}${earliest.slot.text}',
    if (highest != earliest) '${highest.hazard}${highest.slot.text}',
  ]);
}

List<String> parseJapanWarningTimeline(String body, String title) =>
    _summarizeSlots(
      _warningSlots(
        body,
        title,
        DateTime.now().toUtc().add(const Duration(hours: 9)),
      ),
    );

List<String> _summarizeSlots(List<_WarningSlot> slots) {
  if (slots.isEmpty) return const [];
  var first = slots.first;
  var peak = slots.first;
  for (final slot in slots.skip(1)) {
    if (slot.index < first.index ||
        (slot.index == first.index && slot.level > first.level))
      first = slot;
    if (slot.level > peak.level ||
        (slot.level == peak.level && slot.index < peak.index))
      peak = slot;
  }
  return [
    first.text,
    if (peak.index != first.index || peak.level != first.level) peak.text,
  ];
}

List<JapanWarning> parsePrefectureWarnings(String body, Uri source) {
  final doc = html.parse(body);
  final tables = doc.querySelectorAll('table.warn-list-table');
  if (tables.isEmpty) {
    final pageText = doc.body?.text ?? '';
    if (RegExp(r'警報[・と]注意報は[\s\S]{0,20}発表されていません').hasMatch(pageText)) {
      return const [];
    }
    throw const FormatException('Warning tables missing');
  }
  const classes = {
    'is-alert': 2,
    'is-warn': 3,
    'is-danger-warn': 4,
    'is-special-warn': 5,
  };
  const suffixes = {2: '注意報', 3: '警報', 4: '危険警報', 5: '特別警報'};
  final warnings = <Uri, JapanWarning>{};
  for (final table in tables) {
    for (final row in table.querySelectorAll('tr')) {
      final point = row.querySelector('.map-warn-point a[href]');
      if (point == null) continue;
      final url = source.resolve(point.attributes['href']!);
      if (url.scheme != 'https' ||
          url.host != source.host ||
          !url.path.startsWith(source.path) ||
          url.pathSegments.where((part) => part.isNotEmpty).length != 5) {
        continue;
      }
      final titles = <String, int>{...?(warnings[url]?.titles)};
      for (final entry in row.querySelectorAll('.warn-kind-entries span')) {
        final name = entry.text.trim();
        if (name.isEmpty) continue;
        for (final type in classes.entries) {
          if (!entry.classes.contains(type.key)) continue;
          final title = RegExp(r'(警報|注意報)$').hasMatch(name)
              ? name
              : '$name${suffixes[type.value]}';
          titles[title] = type.value;
          break;
        }
      }
      if (titles.isEmpty) continue;
      var best = titles.entries.first;
      for (final entry in titles.entries.skip(1)) {
        if (entry.value > best.value) best = entry;
      }
      warnings[url] = JapanWarning(
        point.text.trim(),
        best.key,
        url,
        titles: Map.unmodifiable(titles),
      );
    }
  }
  return warnings.values.toList(growable: false);
}
