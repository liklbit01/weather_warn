import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Shared empty state; the parent supplies its add action and busy state.
class EmptyLocationsView extends StatelessWidget {
  const EmptyLocationsView({super.key, required this.onAdd, this.busy = false});
  final VoidCallback onAdd;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on_outlined, size: 64),
          const SizedBox(height: 16),
          Text(l.noLocations, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: busy ? null : onAdd,
            icon: const Icon(Icons.add),
            label: Text(l.addLocation),
          ),
        ],
      ),
    );
  }
}
