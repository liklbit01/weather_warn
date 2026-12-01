import 'package:flutter/foundation.dart';
import '../models/area.dart';
import '../services/area_catalog.dart';
import '../services/location_storage.dart';

/// 由 MainPage 建立並管理生命週期，各頁共用同一份地點資料。
enum LocationsError { loadFailed }

class LocationsController extends ChangeNotifier {
  LocationsController({LocationStorage? storage})
      : _storage = storage ?? LocationStorage();

  final LocationStorage _storage;
  AreaCatalog? catalog;
  List<Area> _locations = [];
  List<Area> get locations => List.unmodifiable(_locations);
  bool loading = true;
  bool saving = false;
  LocationsError? error;
  bool _disposed = false;
  bool _reading = false;

  Future<void> load() async {
    if (_reading || saving || _disposed) return;
    _reading = true;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await AreaCatalog.load();
      final saved = await _storage.read();
      if (_disposed) return;
      final lookup = {for (final area in result.selectable) area.key: area};
      catalog = result;
      _locations = [for (final key in saved.toSet())
        if (lookup.containsKey(key)) lookup[key]!];
    } catch (exception, stack) {
      debugPrint('載入地點失敗：$exception\n$stack');
      error = LocationsError.loadFailed;
    } finally {
      _reading = false;
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<bool> replaceLocations(List<Area> next) async {
    if (loading || saving || _disposed || catalog == null) return false;
    // 使用 catalog 內的正式節點，避免存入不可選或重複地點。
    final lookup = {for (final area in catalog!.selectable) area.key: area};
    final keys = next.map((area) => area.key).toList();
    if (keys.toSet().length != keys.length ||
        keys.any((key) => !lookup.containsKey(key))) return false;
    final previous = _locations;
    _locations = [for (final key in keys) lookup[key]!];
    saving = true;
    // 先更新清單，讓拖曳排序立即反映在畫面；失敗則回復。
    notifyListeners();
    try {
      await _storage.write(keys);
      return true;
    } catch (exception, stack) {
      debugPrint('儲存地點失敗：$exception\n$stack');
      _locations = previous;
      return false;
    } finally {
      saving = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
