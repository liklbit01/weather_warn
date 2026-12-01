import '../models/area.dart';
import 'app_localizations.dart';

extension AreaLabels on Area {
  String countryLabel(AppLocalizations l10n) => switch (country) {
    'taiwan' => l10n.taiwan,
    'japan' => l10n.japan,
    _ => country,
  };

  String displayName(AppLocalizations l10n) =>
      type == 'country' ? countryLabel(l10n) : name;

  String displayPath(AppLocalizations l10n) =>
      [countryLabel(l10n), ...path.skip(1)].join(' › ');
}
