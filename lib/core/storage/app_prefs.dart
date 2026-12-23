import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs(this._prefs);

  static const _routeKey = 'selectedRouteId';
  static const _dateKey = 'selectedDate';
  static const _localeKey = 'localeCode';
  static const _themeKey = 'themeMode';

  final SharedPreferences _prefs;

  SharedPreferences get storage => _prefs;

  static Future<AppPrefs> load() async {
    return AppPrefs(await SharedPreferences.getInstance());
  }

  String? get routeId => _prefs.getString(_routeKey);

  String? get dateYmd => _prefs.getString(_dateKey);

  String get localeCode => _prefs.getString(_localeKey) ?? 'en';

  String get themeModeCode =>
      _prefs.getString(_themeKey) == 'light' ? 'light' : 'dark';

  Future<void> saveSelection({
    required String routeId,
    required String dateYmd,
  }) async {
    await _prefs.setString(_routeKey, routeId);
    await _prefs.setString(_dateKey, dateYmd);
  }

  Future<void> saveLocale(String localeCode) async {
    await _prefs.setString(_localeKey, localeCode);
  }

  Future<void> saveThemeMode(String themeMode) async {
    await _prefs.setString(_themeKey, themeMode);
  }
}
