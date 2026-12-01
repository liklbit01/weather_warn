import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/area_labels.dart';
import '../models/area.dart';
import '../controllers/locations_controller.dart';
import 'add_location_flow.dart';
import '../widgets/empty_locations_view.dart';

class LocationsPage extends StatefulWidget {
  const LocationsPage({super.key, required this.controller});
  final LocationsController controller;
  @override
  State<LocationsPage> createState() => _LocationsPageState();
}

class _LocationsPageState extends State<LocationsPage> {
  bool sorting = false;
  bool adding = false;
  LocationsController get state => widget.controller;
  List<Area> get locations => state.locations;
  bool get busy => state.saving;
  bool get loading => state.loading;
  LocationsError? get error => state.error;
  AppLocalizations get l10n => AppLocalizations.of(context)!;

  Future<bool>? pendingSave;

  Future<bool> save(List<Area> next) async {
    final operation = state.replaceLocations(next);
    pendingSave = operation;
    final success = await operation;
    if (!mounted) return success;
    if (locations.length < 2) setState(() => sorting = false);
    if (!success)
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.saveLocationsError)));
    return success;
  }

  Future<void> remove(Area area) async {
    if (busy) return;
    final originalIndex = locations.indexWhere((item) => item.key == area.key);
    if (originalIndex < 0) return;
    final nextKey = originalIndex + 1 < locations.length
        ? locations[originalIndex + 1].key
        : null;
    final previousKey = originalIndex > 0
        ? locations[originalIndex - 1].key
        : null;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final success = await save([
      for (final item in locations)
        if (item.key != area.key) item,
    ]);
    if (!mounted || !success) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.locationRemoved(area.displayName(l10n))),
        duration: const Duration(seconds: 6),
        persist: false,
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () async {
            // A save started after deletion may still be finishing.
            final operation = pendingSave;
            if (operation != null) await operation;
            if (!mounted || locations.any((item) => item.key == area.key))
              return;
            final next = [...locations];
            final following = next.indexWhere((item) => item.key == nextKey);
            final preceding = next.indexWhere(
              (item) => item.key == previousKey,
            );
            final insertionIndex = following >= 0
                ? following
                : preceding >= 0
                ? preceding + 1
                : originalIndex.clamp(0, next.length).toInt();
            next.insert(insertionIndex, area);
            await save(next);
          },
        ),
      ),
    );
  }

  Future<void> add() async {
    if (adding) return;
    setState(() => adding = true);
    try {
      await addLocation(
        context,
        state,
        onSaveStarted: (operation) {
          pendingSave = operation;
        },
      );
    } finally {
      if (mounted) setState(() => adding = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(l10n.locationsTitle),
        actions: [
          if (locations.length >= 2)
            IconButton(
              tooltip: sorting ? l10n.finishSorting : l10n.sortLocations,
              onPressed: busy ? null : () => setState(() => sorting = !sorting),
              icon: Icon(sorting ? Icons.check : Icons.sort),
            ),
          IconButton(
            tooltip: l10n.addLocation,
            onPressed: loading || error != null || busy || adding ? null : add,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.loadLocationsError),
                    TextButton(onPressed: state.load, child: Text(l10n.retry)),
                  ],
                ),
              ),
            )
          : locations.isEmpty
          ? Center(
              child: EmptyLocationsView(onAdd: add, busy: busy || adding),
            )
          : Column(
              children: [
                if (sorting)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(l10n.sortHint),
                  ),
                if (busy) const LinearProgressIndicator(),
                Expanded(
                  child: ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    itemCount: locations.length,
                    onReorder: (oldIndex, newIndex) {
                      if (!sorting || busy) return;
                      if (newIndex > oldIndex) newIndex--;
                      final next = [...locations];
                      next.insert(newIndex, next.removeAt(oldIndex));
                      save(next);
                    },
                    itemBuilder: (context, index) {
                      final area = locations[index];
                      return ListTile(
                        key: ValueKey(area.key),
                        leading: const Icon(Icons.location_on_outlined),
                        title: Text(area.displayName(l10n)),
                        subtitle: Text(area.displayPath(l10n)),
                        trailing: sorting
                            ? ReorderableDragStartListener(
                                index: index,
                                enabled: !busy,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Icon(Icons.drag_handle),
                                ),
                              )
                            : IconButton(
                                tooltip: l10n.removeLocation(
                                  area.displayName(l10n),
                                ),
                                onPressed: busy ? null : () => remove(area),
                                icon: const Icon(Icons.delete_outline),
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
    ),
  );
}
