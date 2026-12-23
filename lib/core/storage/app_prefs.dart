import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs(this._prefs);

  static const _routeKey = 'selectedRouteId';
  static const _dateKey = 'selectedDate';

  final SharedPreferences _prefs;

  static Future<AppPrefs> load() async {
    return AppPrefs(await SharedPreferences.getInstance());
  }

  String? get routeId => _prefs.getString(_routeKey);

  String? get dateYmd => _prefs.getString(_dateKey);

  Future<void> saveSelection({
    required String routeId,
    required String dateYmd,
  }) async {
    await _prefs.setString(_routeKey, routeId);
    await _prefs.setString(_dateKey, dateYmd);
  }
}
