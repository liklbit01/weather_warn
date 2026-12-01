import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/area_labels.dart';
import '../models/area.dart';
import '../services/area_catalog.dart';

class AreaPicker extends StatefulWidget {
  const AreaPicker({
    super.key,
    required this.catalog,
    required this.added,
    required this.onAdd,
  });
  final AreaCatalog catalog;
  final Set<String> added;
  final Future<bool> Function(Area area) onAdd;
  @override
  State<AreaPicker> createState() => _AreaPickerState();
}

class _AreaPickerState extends State<AreaPicker> {
  final controller = TextEditingController();
  final trail = <Area>[];
  bool saving = false;
  bool finishing = false;
  late final Set<String> added = {...widget.added};

  void stepBack() {
    if (AreaCatalog.normalize(controller.text).isNotEmpty) {
      setState(() => controller.clear());
    } else if (trail.isNotEmpty) {
      setState(() => trail.removeLast());
    }
  }

  void back() {
    if (AreaCatalog.normalize(controller.text).isNotEmpty || trail.isNotEmpty) {
      stepBack();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> select(Area area) async {
    if (saving || finishing || !area.selectable || added.contains(area.key))
      return;
    setState(() => saving = true);
    var success = false;
    try {
      success = await widget.onAdd(area);
    } catch (_) {
      // Keep the picker open so the user can retry a failed save.
    }
    if (!mounted) return;
    setState(() {
      saving = false;
      if (success) added.add(area.key);
    });
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    if (success) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.locationAdded(area.displayName(l10n))),
          duration: const Duration(seconds: 3),
          persist: false,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.saveLocationsError),
        ),
      );
    }
  }

  void finish() {
    if (saving || finishing) return;
    setState(() => finishing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final searching = AreaCatalog.normalize(controller.text).isNotEmpty;
    final items = searching
        ? widget.catalog.search(controller.text)
        : trail.isEmpty
        ? widget.catalog.roots
        : trail.last.children;
    return PopScope<void>(
      canPop: !saving && (finishing || (!searching && trail.isEmpty)),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !saving && !finishing) stepBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: saving || finishing ? null : back),
          title: Text(l10n.addLocation),
          actions: [
            TextButton(
              onPressed: saving || finishing ? null : finish,
              child: Text(l10n.finishAdding),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (saving) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: controller,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.searchLocationHint,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                    suffixIcon: controller.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.clearSearch,
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => controller.clear()),
                          ),
                  ),
                ),
              ),
              if (!searching)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => setState(() => trail.clear()),
                          child: Text(l10n.allLocations),
                        ),
                        for (var i = 0; i < trail.length; i++) ...[
                          const Icon(Icons.chevron_right, size: 16),
                          TextButton(
                            onPressed: () => setState(
                              () => trail.removeRange(i + 1, trail.length),
                            ),
                            child: Text(trail[i].displayName(l10n)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? Center(child: Text(l10n.noMatchingLocations))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final area = items[index];
                          final isAdded = added.contains(area.key);
                          return ListTile(
                            title: Text(area.displayName(l10n)),
                            subtitle: searching
                                ? Text(area.displayPath(l10n))
                                : null,
                            onTap: !searching && area.children.isNotEmpty
                                ? () => setState(() => trail.add(area))
                                : area.selectable &&
                                      !isAdded &&
                                      !saving &&
                                      !finishing
                                ? () => select(area)
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (area.selectable)
                                  IconButton(
                                    tooltip: isAdded
                                        ? l10n.alreadyAdded
                                        : l10n.addNamedLocation(
                                            area.displayName(l10n),
                                          ),
                                    onPressed: isAdded || saving || finishing
                                        ? null
                                        : () => select(area),
                                    icon: Icon(
                                      isAdded
                                          ? Icons.check_circle_outline
                                          : Icons.add_circle_outline,
                                    ),
                                  ),
                                if (!searching && area.children.isNotEmpty)
                                  const Icon(Icons.chevron_right),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
