import 'package:flutter/material.dart';

import '../controllers/locations_controller.dart';
import 'area_picker_page.dart';

/// Both entry points use the same picker, duplicate check, save and error UI.
Future<void> addLocation(
  BuildContext context,
  LocationsController locations, {
  void Function(Future<bool> operation)? onSaveStarted,
}) async {
  final catalog = locations.catalog;
  if (locations.loading ||
      locations.saving ||
      locations.error != null ||
      catalog == null)
    return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (_) => AreaPicker(
        catalog: catalog,
        added: locations.locations.map((area) => area.key).toSet(),
        onAdd: (area) async {
          if (locations.locations.any((item) => item.key == area.key))
            return true;
          final operation = locations.replaceLocations([
            ...locations.locations,
            area,
          ]);
          // Allow a pending undo to wait for each individual add save.
          onSaveStarted?.call(operation);
          return await operation;
        },
      ),
    ),
  );
}
