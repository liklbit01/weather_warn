import 'package:flutter/material.dart';
import '../controllers/language_controller.dart';
import '../controllers/settings_controller.dart';
import '../l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.language, required this.settings});
  final LanguageController language;
  final SettingsController settings;

  Future<void> _save(BuildContext context, Future<bool> operation) async {
    final success = await operation;
    if (!context.mounted || success) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(AppLocalizations.of(context)!.saveSettingsError)));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([language, settings]),
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final busy = language.saving || settings.saving;
      return Scaffold(
        appBar: AppBar(title: Text(l10n.settingsTitle)),
        body: SafeArea(child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            if (busy) const LinearProgressIndicator(),
            _SettingsRow<AppLanguage>(
              icon: Icons.language,
              label: l10n.languageTitle,
              value: language.language,
              options: {
                AppLanguage.system: l10n.followSystem,
                AppLanguage.zh: '繁體中文',
                AppLanguage.en: 'English',
                AppLanguage.ja: '日本語',
              },
              onChanged: busy ? null : (value) => _save(context, language.select(value)),
            ),
            const Divider(height: 1),
            _SettingsRow<ThemeMode>(
              icon: Icons.palette_outlined,
              label: l10n.appearanceTitle,
              value: settings.themeMode,
              options: {
                ThemeMode.light: l10n.lightTheme,
                ThemeMode.dark: l10n.darkTheme,
                ThemeMode.system: l10n.followSystem,
              },
              onChanged: busy ? null : (value) => _save(context, settings.setThemeMode(value)),
            ),
            const Divider(height: 1),
            _SettingsRow<TemperatureUnit>(
              icon: Icons.thermostat_outlined,
              label: l10n.temperatureTitle,
              value: settings.temperatureUnit,
              options: {
                TemperatureUnit.celsius: l10n.celsius,
                TemperatureUnit.fahrenheit: l10n.fahrenheit,
              },
              onChanged: busy ? null : (value) => _save(context, settings.setTemperatureUnit(value)),
            ),
            const Divider(height: 1),
          ],
        )),
      );
    },
  );
}

/// Keep each setting on one row; wrap the control below its label on narrow
/// screens or with large text so the dropdown does not overflow.
class _SettingsRow<T> extends StatelessWidget {
  const _SettingsRow({required this.icon, required this.label,
    required this.value, required this.options, required this.onChanged});
  final IconData icon;
  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final title = Row(children: [
      Icon(icon), const SizedBox(width: 12), Expanded(child: Text(label)),
    ]);
    final dropdown = Semantics(
      label: label,
      child: DropdownButtonHideUnderline(child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        items: [for (final option in options.entries)
          DropdownMenuItem(value: option.key, child: Text(option.value,
            maxLines: 2, overflow: TextOverflow.ellipsis))],
        onChanged: onChanged == null ? null : (next) {
          if (next != null) onChanged!(next);
        },
      )),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: LayoutBuilder(builder: (context, constraints) {
        final stacked = constraints.maxWidth < 320 ||
            MediaQuery.textScalerOf(context).scale(16) > 22;
        if (stacked) return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [title, Padding(padding: const EdgeInsets.only(left: 36),
            child: dropdown)],
        );
        return Row(children: [
          Expanded(child: title), const SizedBox(width: 12),
          SizedBox(width: constraints.maxWidth * 0.52, child: dropdown),
        ]);
      }),
    );
  }
}
