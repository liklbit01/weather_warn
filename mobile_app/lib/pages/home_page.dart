import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/weather_source.dart';
import '../services/japan_warning.dart';
import '../services/taiwan_warning.dart';

import '../controllers/locations_controller.dart';
import '../controllers/settings_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/area.dart';
import '../services/weather_service.dart';
import 'add_location_flow.dart';
import '../widgets/empty_locations_view.dart';

typedef _WarningGroup = ({Area area, List<JapanWarning> warnings});

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.locations, required this.settings});
  final LocationsController locations;
  final SettingsController settings;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _adding = false;
  final _service = WeatherService();
  final _warnings = <String, Future<List<JapanWarning>>>{};
  final _taiwanWarnings = <String, Future<List<TaiwanWarning>>>{};
  final _warningGroups = <String, Future<List<_WarningGroup>>>{};
  final _requests = <String, Future<WeatherData>>{};
  @override
  void initState() {
    super.initState();
    widget.locations.addListener(_changed);
    widget.settings.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.locations.removeListener(_changed);
    widget.settings.removeListener(_changed);
    _service.dispose();
    super.dispose();
  }

  Future<void> _addLocation() async {
    if (_adding) return;
    setState(() => _adding = true);
    try {
      await addLocation(context, widget.locations);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _openLink(Uri url) async {
    try {
      if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Keep the forecast visible and report a failed external launch.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.openLinkError)),
    );
  }

  Future<void> _refresh() async {
    _service.clear();
    final current = widget.locations.locations;
    setState(() {
      _requests.clear();
      _warnings.clear();
      _taiwanWarnings.clear();
      _warningGroups.clear();
      for (final area in current) {
        _requests[area.key] = _service.fetch(area);
        if (area.country == 'taiwan') {
          _taiwanWarnings[area.key] = _service.fetchTaiwanWarnings(area);
        } else if (_supportsJapanWarning(area)) {
          if (area.type == 'municipality') {
            _warnings[area.key] = _service.fetchJapanWarnings(area);
          } else {
            _warningGroups[area.key] = _fetchWarningGroups(area);
          }
        }
      }
    });
    await Future.wait([
      for (final request in [
        ..._requests.values,
        ..._warnings.values,
        ..._taiwanWarnings.values,
        ..._warningGroups.values,
      ])
        request.then<void>((_) {}, onError: (Object _) {}),
    ]);
  }

  bool _supportsJapanWarning(Area area) =>
      area.country == 'japan' &&
      const {'region', 'prefecture', 'municipality'}.contains(area.type);

  Widget _warningBadge(String title, int level) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (background, foreground) = switch (level) {
      2 => (const Color(0xFFF2E700), const Color(0xFF171717)),
      3 => (const Color(0xFFB91C1C), Colors.white),
      4 => (const Color(0xFF6B2181), Colors.white),
      5 => (Colors.black, Colors.white),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
        border: level == 5 && theme.brightness == Brightness.dark
            ? Border.all(color: const Color(0xFFBDBDBD))
            : null,
      ),
      child: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(color: foreground),
      ),
    );
  }

  Future<List<_WarningGroup>> _fetchWarningGroups(Area area) {
    final prefectures = area.type == 'prefecture'
        ? [area]
        : area.children.where((child) => child.type == 'prefecture');
    return Future.wait([
      for (final prefecture in prefectures)
        _service
            .fetchPrefectureWarnings(prefecture)
            .then((warnings) => (area: prefecture, warnings: warnings)),
    ]);
  }

  int _highestLevel(JapanWarning warning) =>
      warning.titles.values.reduce((a, b) => a > b ? a : b);

  Widget _warningSummary(Area area, AppLocalizations l) {
    return FutureBuilder<List<_WarningGroup>>(
      future: _warningGroups.putIfAbsent(
        area.key,
        () => _fetchWarningGroups(area),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () => setState(() {
              _warningGroups[area.key] = _fetchWarningGroups(area);
            }),
            child: Text('${l.weatherWarnings} · ${l.retry}'),
          );
        }
        final groups = snapshot.data!;
        final warnings = [for (final group in groups) ...group.warnings];
        if (warnings.isEmpty) return Text(l.noActiveWarnings);
        final level = warnings
            .map(_highestLevel)
            .reduce((a, b) => a > b ? a : b);
        final names = [
          for (final warning in warnings)
            if (_highestLevel(warning) == level) warning.area,
          for (final warning in warnings)
            if (_highestLevel(warning) != level) warning.area,
        ];
        const labels = {2: '注意報', 3: '警報', 4: '危険警報', 5: '特別警報'};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(),
            _warningSummaryRow(
              badge: _warningBadge(labels[level]!, level),
              areas: names,
              localizations: l,
              onTap: () => _showWarningDetails(area, groups, l),
              trailing: const Icon(Icons.chevron_right),
              actionLabel: l.viewAllWarnings,
            ),
          ],
        );
      },
    );
  }

  void _showWarningDetails(
    Area area,
    List<_WarningGroup> groups,
    AppLocalizations l,
  ) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text('${area.name} · ${l.weatherWarnings}')),
          body: ListView(
            children: [
              for (final group in groups.where(
                (group) => group.warnings.isNotEmpty,
              ))
                if (area.type == 'region')
                  ExpansionTile(
                    key: PageStorageKey(group.area.key),
                    title: Text(group.area.name),
                    subtitle: Text(
                      l.affectedWarningAreas(group.warnings.length),
                    ),
                    children: [
                      for (final warning in group.warnings)
                        _warningDetailRow(warning),
                    ],
                  )
                else
                  for (final warning in group.warnings)
                    _warningDetailRow(warning),
            ],
          ),
        ),
      ),
    );
  }

  Widget _warningDetailRow(JapanWarning warning) {
    return ListTile(
      onTap: () => _openLink(warning.url),
      title: Text(warning.area),
      subtitle: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final entry in warning.titles.entries)
            _warningBadge(entry.key, entry.value),
        ],
      ),
      trailing: const Icon(Icons.open_in_new, size: 18),
    );
  }

  Widget _taiwanWarningBadge(TaiwanWarning warning) {
    final (background, foreground) = switch (warning.color) {
      TaiwanWarningColor.yellow => (const Color(0xFFF2DE31), Colors.black),
      TaiwanWarningColor.orange => (const Color(0xFFFF9800), Colors.black),
      TaiwanWarningColor.red => (const Color(0xFFB91C1C), Colors.white),
      TaiwanWarningColor.purple => (const Color(0xFF6B2181), Colors.white),
      TaiwanWarningColor.green => (const Color(0xFF237536), Colors.white),
      null => (null, null),
    };
    if (background == null) return Text(warning.title);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        warning.title,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }

  Widget _warningSummaryRow({
    required Widget badge,
    required List<String> areas,
    required AppLocalizations localizations,
    required VoidCallback onTap,
    required Widget trailing,
    String? actionLabel,
  }) {
    const previewLimit = 3;
    final preview = areas.take(previewLimit).join('、');
    final areaLine = areas.length > previewLimit
        ? '$preview… · ${localizations.affectedWarningAreas(areas.length)}'
        : preview;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  badge,
                  if (areaLine.isNotEmpty) Text(areaLine),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (actionLabel != null) Text(actionLabel),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _taiwanWarning(Area area, AppLocalizations l) {
    return FutureBuilder<List<TaiwanWarning>>(
      future: _taiwanWarnings.putIfAbsent(
        area.key,
        () => _service.fetchTaiwanWarnings(area),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () => setState(() {
              _taiwanWarnings[area.key] = _service.fetchTaiwanWarnings(area);
            }),
            child: Text('${l.weatherWarnings} · ${l.retry}'),
          );
        }
        final warnings = snapshot.data!;
        if (warnings.isEmpty) return Text(l.noTaiwanWarnings);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(),
            for (final warning in warnings)
              if (area.type == 'county')
                _warningSummaryRow(
                  badge: _taiwanWarningBadge(warning),
                  areas: warning.affectedTowns,
                  localizations: l,
                  onTap: () => _openLink(warning.url),
                  trailing: const Icon(Icons.open_in_new, size: 16),
                )
              else
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => _openLink(warning.url),
                  title: Align(
                    alignment: Alignment.centerLeft,
                    child: _taiwanWarningBadge(warning),
                  ),
                  subtitle: warning.detail.isEmpty ? null : Text(warning.detail),
                  trailing: const Icon(Icons.open_in_new, size: 16),
                ),
          ],
        );
      },
    );
  }

  Widget _warning(Area area, AppLocalizations l) {
    if (area.type != 'municipality') return _warningSummary(area, l);
    return FutureBuilder<List<JapanWarning>>(
      future: _warnings.putIfAbsent(
        area.key,
        () => _service.fetchJapanWarnings(area),
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        if (snapshot.hasError) {
          return TextButton(
            onPressed: () => setState(() {
              _warnings[area.key] = _service.fetchJapanWarnings(area);
            }),
            child: Text('${l.weatherWarnings} · ${l.retry}'),
          );
        }
        final warnings = snapshot.data;
        if (warnings == null ||
            warnings.every((warning) => warning.titles.isEmpty)) {
          return Text(l.noActiveWarnings);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(),
            for (final warning in warnings)
              InkWell(
                onTap: () => _openLink(warning.url),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      if (warning.titles.isEmpty) ...[
                        const Icon(Icons.location_on_outlined),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (warning.area.isNotEmpty) Text(warning.area),
                            if (warning.titles.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    for (final entry in warning.titles.entries)
                                      _warningBadge(entry.key, entry.value),
                                  ],
                                ),
                              ),
                            if (warning.timeline.isNotEmpty)
                              Text(
                                '${l.earliestWarningImpact} · ${warning.timeline.first}',
                              ),
                            if (warning.timeline.length > 1)
                              Text(
                                '${l.highestWarningSeverity} · ${warning.timeline[1]}',
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.open_in_new, size: 16),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locations = widget.locations;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.homeTitle),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: l.refreshWeather,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: locations.loading
          ? const Center(child: CircularProgressIndicator())
          : locations.error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.loadLocationsError),
                  TextButton(onPressed: locations.load, child: Text(l.retry)),
                ],
              ),
            )
          : locations.locations.isEmpty
          ? Center(
              child: EmptyLocationsView(
                onAdd: _addLocation,
                busy: _adding || locations.saving,
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                children: [
                  for (final area in locations.locations) _card(area, l),
                ],
              ),
            ),
    );
  }

  Widget _card(Area area, AppLocalizations l) => Card(
    key: ValueKey(area.key),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(area.name, style: Theme.of(context).textTheme.titleLarge),
          Text(area.breadcrumb, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          FutureBuilder<WeatherData>(
            future: _requests.putIfAbsent(area.key, () => _service.fetch(area)),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: LinearProgressIndicator(),
                );
              }
              if (snapshot.hasError || !snapshot.hasData) {
                return Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(l.weatherLoadError),
                    TextButton(
                      onPressed: () => setState(() {
                        _requests[area.key] = _service.fetch(area);
                      }),
                      child: Text(l.retry),
                    ),
                  ],
                );
              }
              return Tooltip(
                message: l.openWeatherSource,
                child: Semantics(
                  button: true,
                  link: true,
                  label: l.openWeatherSource,
                  child: InkWell(
                    onTap: () => _openLink(weatherSourceUrl(area)),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(child: _weather(snapshot.data!, l)),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.open_in_new,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (area.country == 'taiwan')
            _taiwanWarning(area, l)
          else if (_supportsJapanWarning(area))
            _warning(area, l),
          if (area.country == 'taiwan') Text('${l.closureInformation}: TODO'),
        ],
      ),
    ),
  );
  Widget _weather(WeatherData data, AppLocalizations l) {
    final settings = widget.settings;
    String temperature(double? c, double? f) {
      final value = settings.temperatureUnit == TemperatureUnit.fahrenheit
          ? f ?? (c == null ? null : settings.displayTemperature(c))
          : c;
      return value == null ? '—' : '${value.round()}';
    }

    final fallback = Icon(
      data.description.contains('雪')
          ? Icons.ac_unit
          : data.description.contains('雨')
          ? Icons.water_drop
          : data.description.contains('曇') ||
                data.description.contains('雲') ||
                data.description.contains('陰')
          ? Icons.cloud
          : data.description.contains('晴')
          ? Icons.wb_sunny
          : Icons.cloud_outlined,
      size: 40,
    );
    final url = data.icon;
    final icon = url == null
        ? fallback
        : url.endsWith('.svg')
        ? SvgPicture.network(
            url,
            width: 64,
            height: 48,
            placeholderBuilder: (_) => fallback,
            errorBuilder: (_, __, ___) => fallback,
          )
        : Image.network(
            url,
            width: 64,
            height: 48,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => fallback,
          );
    final range =
        '${temperature(data.low, data.lowF)}~${temperature(data.high, data.highF)}${settings.temperatureSymbol}';
    return Row(
      children: [
        SizedBox(
          width: 56,
          height: 48,
          child: Semantics(
            label: data.description,
            image: true,
            child: ExcludeSemantics(child: icon),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(range, maxLines: 1, softWrap: false),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '${l.rainProbability}${data.rain == null ? '—' : '${data.rain}%'}',
              maxLines: 1,
              softWrap: false,
            ),
          ),
        ),
      ],
    );
  }
}
