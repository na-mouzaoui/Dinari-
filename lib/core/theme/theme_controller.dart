import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';

/// Thème clair / sombre / système, persisté en base.
class ThemeController extends ChangeNotifier {
  ThemeController(this._db, this._mode);

  final AppDatabase _db;
  ThemeMode _mode;

  ThemeMode get mode => _mode;

  static Future<ThemeController> load(AppDatabase db) async {
    final stored = await db.readSetting('themeMode');
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == stored,
      orElse: () => ThemeMode.system,
    );
    return ThemeController(db, mode);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
    await _db.writeSetting('themeMode', mode.name);
  }
}
