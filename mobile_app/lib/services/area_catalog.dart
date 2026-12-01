import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/area.dart';

class AreaCatalog {
  AreaCatalog(this.roots, this.selectable);
  final List<Area> roots, selectable;
  static String normalize(String text) =>
      text.toLowerCase().replaceAll('臺', '台').replaceAll('　', ' ').trim();
  static const countryAliases = {
    'taiwan': ['台灣', '臺灣', '台湾', 'Taiwan'],
    'japan': ['日本', 'Japan'],
  };

  List<Area> search(String text) {
    final query = normalize(text);
    if (query.isEmpty) return [];
    final terms = query.split(RegExp(r'\s+'));
    return selectable.where((area) {
      final searchable = normalize(
        [area.breadcrumb, ...?countryAliases[area.country]].join(' '),
      );
      return terms.every(searchable.contains);
    }).toList();
  }

  static Future<AreaCatalog> load() async => AreaCatalog.fromJson(
    jsonDecode(await rootBundle.loadString('assets/data/areas.json'))
        as Map<String, dynamic>,
  );

  factory AreaCatalog.fromJson(Map<String, dynamic> raw) {
    final roots = <Area>[];
    final selectable = <Area>[];
    final seen = <String>{};
    const allowed = {'region', 'prefecture', 'municipality', 'county', 'town'};
    for (final entry in raw.entries) {
      final country = entry.key;
      final config = entry.value as Map<String, dynamic>;
      final data = config['data'] as Map<String, dynamic>;
      final warningNames = data['warn_5']?['data'] as Map<String, dynamic>?;
      final levels = List<String>.from(config['level']['weather']);
      final countryName = switch (country) {
        'taiwan' => '台灣',
        'japan' => '日本',
        _ => country,
      };
      final warningsByCity = <String, Map<String, String>>{};
      for (final entry in (warningNames ?? const <String, dynamic>{}).entries) {
        final id = entry.key;
        if (id.length <= 2) continue;
        final name = entry.value['name'] as String;
        final cityId = id.substring(0, id.length - 2);
        (warningsByCity[cityId] ??= {})[id] = name;
      }
      List<Area> parse(
        Map<String, dynamic> parent,
        int depth,
        List<String> path,
        Map<String, String> ids,
      ) {
        if (depth >= levels.length) return [];
        final type = levels[depth];
        final group = data[type] as Map<String, dynamic>;
        final names = group['data'] as Map<String, dynamic>;
        return (parent[type] as List<dynamic>? ?? []).map((value) {
          final row = value as Map<String, dynamic>;
          final id = row['id'].toString();
          final name = (names[id] as Map<String, dynamic>)['name'] as String;
          final fullPath = [...path, name];
          final fullIds = {...ids, type: id};
          final area = Area(
            country: country,
            type: type,
            id: id,
            name: name,
            path: fullPath,
            ids: fullIds,
            warningAreas: country == 'japan' && type == 'municipality'
                ? warningsByCity[id] ?? const {}
                : const {},
            selectable: allowed.contains(type) && group['selectable'] == true,
            children: parse(row, depth + 1, fullPath, fullIds),
          );
          if (area.selectable && seen.add(area.key)) selectable.add(area);
          return area;
        }).toList();
      }

      roots.add(
        Area(
          country: country,
          type: 'country',
          id: country,
          name: countryName,
          path: [countryName],
          selectable: false,
          children: parse(config['children'] as Map<String, dynamic>, 0, [
            countryName,
          ], {}),
        ),
      );
    }
    return AreaCatalog(roots, selectable);
  }
}
