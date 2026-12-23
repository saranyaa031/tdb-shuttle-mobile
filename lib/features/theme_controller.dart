import 'package:flutter/material.dart';

import '../core/storage/app_prefs.dart';

class ThemeController extends ChangeNotifier {
  ThemeController(this._prefs)
    : mode = _prefs.themeModeCode == 'light' ? ThemeMode.light : ThemeMode.dark;

  final AppPrefs _prefs;
  ThemeMode mode;

  bool get isDark => mode != ThemeMode.light;

  Future<void> toggle() {
    return setMode(isDark ? ThemeMode.light : ThemeMode.dark);
  }

  Future<void> setMode(ThemeMode next) async {
    final resolved = next == ThemeMode.light ? ThemeMode.light : ThemeMode.dark;
    if (resolved == mode) {
      return;
    }
    mode = resolved;
    notifyListeners();
    await _prefs.saveThemeMode(resolved == ThemeMode.light ? 'light' : 'dark');
  }
}
